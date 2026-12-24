/**
 * POST /api/imports, with the user's Supabase access token as bearer token:
 *   {"url": "https://www.instagram.com/reel/…", "language": "en"}   a link
 *   {"video": "<user id>/<name>.mp4", "language": "en"}             a file the
 *       app has put in the import-videos bucket, deleted when we're done
 * Answers 202 {"id": …}; the app then follows the row in recipe_imports.
 */
import { fetchClip, type Clip } from "./download.js";
import { sourceOf } from "./links.js";
import { asLanguage, ImportProblem, videoType, writeRecipe, type Language } from "./recipe.js";
import { Supabase } from "./supabase.js";

/** Vercel stops the function after 300 seconds; leave time to save the outcome. */
const TIME_BUDGET = 280_000;

type Job = { link: string } | { video: string };

const refuse = (status: number, error: string) => ({ response: Response.json({ error }, { status }) });

export async function startImport(request: Request): Promise<{ response: Response; work?: () => Promise<void> }> {
  const deadline = Date.now() + TIME_BUDGET;
  const token = request.headers.get("authorization")?.match(/^Bearer (\S+)$/i)?.[1];
  if (!token) return refuse(401, "not_signed_in");

  const body = ((await request.json().catch(() => null)) ?? {}) as Record<string, unknown>;
  const job = readJob(body);
  if (!job) return refuse(400, "not_supported");
  const language = asLanguage(body.language);

  const supabase = new Supabase(token);
  const link = "link" in job ? job.link : null;
  let started: Response;
  try {
    started = await supabase.startImport(link, link ? sourceOf(link)! : "manual", language);
  } catch (error) {
    console.error("Supabase is unreachable:", error);
    return refuse(502, "failed");
  }
  if (started.status === 401 || started.status === 403) return refuse(401, "not_signed_in");
  if (!started.ok) {
    const text = await started.text();
    if (text.includes("too_many_imports")) return refuse(429, "too_many_imports");
    console.error("start_import:", started.status, text.slice(0, 300));
    return refuse(502, "failed");
  }
  const id = (await started.json()) as string;
  return { response: Response.json({ id }, { status: 202 }), work: () => run(supabase, id, job, language, deadline) };
}

function readJob({ url, video }: Record<string, unknown>): Job | null {
  if (typeof url === "string" && url.length <= 2000 && sourceOf(url)) return { link: url };
  if (typeof video === "string" && /^[\da-f-]{36}\/[\w-]{1,80}\.mp4$/.test(video)) return { video };
  return null;
}

/** Does the import and saves how it went. Never throws. */
async function run(supabase: Supabase, id: string, job: Job, language: Language, deadline: number): Promise<void> {
  let outcome: object;
  try {
    const clip = "link" in job ? await fetchClip(job.link) : await uploaded(supabase, job.video);
    if (clip.video && !videoType(clip.video)) clip.video = null;
    console.info(`import ${id}: ${clip.video?.length ?? 0} bytes of video, ${clip.caption.length} characters of caption`);
    if (!clip.video && !clip.caption) throw new ImportProblem("unavailable");
    await supabase.update(id, { status: "watching" });
    outcome = { status: "ready", draft: await writeRecipe(clip, language, deadline) };
  } catch (error) {
    console.error(`import ${id}:`, error);
    outcome = { status: "failed", error: error instanceof ImportProblem ? error.code : "failed" };
  }
  try {
    await supabase.update(id, outcome);
  } catch (error) {
    // The app gives up on an import that stops moving, so nothing hangs.
    console.error(`import ${id}: could not save the outcome:`, error);
  }
}

async function uploaded(supabase: Supabase, path: string): Promise<Clip> {
  try {
    return { video: await supabase.readVideo(path), caption: "" };
  } finally {
    await supabase.deleteVideo(path).catch((error) => console.error("could not delete the video:", error));
  }
}
