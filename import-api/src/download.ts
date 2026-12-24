/**
 * Gets a post's video and caption. Instagram and TikTok refuse servers that
 * aren't logged in, so TikTok goes through tikwm.com, a free download site,
 * and Instagram through Apify's Instagram scraper. When only the caption comes
 * back that is still useful: many hold the whole recipe.
 *
 * Same approach as the Budapest trip app.
 */
import { resolveInstagram, sourceOf } from "./links.js";

/** `video` is null when only the caption could be had; both empty means nothing. */
export type Clip = { video: Uint8Array | null; caption: string };

/** The model gets the video inside the request, so there is a limit. */
export const MAX_VIDEO_BYTES = 45 * 1000 * 1000;

const HEADERS = {
  "User-Agent":
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36",
  "Accept-Language": "en-US,en;q=0.9",
};

type Found = { videoUrl: string | null; caption: string };

export async function fetchClip(link: string): Promise<Clip> {
  const { videoUrl, caption } = sourceOf(link) === "tiktok" ? await findTikTok(link) : await findInstagram(link);
  const video = videoUrl ? await attempt("video", async () => readCapped(await get(videoUrl, 45_000))) : null;
  return { video, caption };
}

async function findTikTok(link: string): Promise<Found> {
  const found = await attempt("tikwm", async () => {
    const reply = await get(`https://www.tikwm.com/api/?${new URLSearchParams({ url: link, hd: "0" })}`, 30_000);
    const body = (await reply.json()) as { code?: number; msg?: string; data?: { title?: string; play?: string } };
    if (body.code !== 0 || !body.data) throw new Error(body.msg ?? "bad reply");
    const { play, title } = body.data;
    return { videoUrl: play ? new URL(play, "https://www.tikwm.com").toString() : null, caption: title?.trim() ?? "" };
  });
  if (found?.videoUrl || found?.caption) return found;
  // TikTok's own endpoint for embedding posts; its title is the caption.
  const caption = await attempt("tiktok oembed", async () => {
    const reply = await get(`https://www.tiktok.com/oembed?${new URLSearchParams({ url: link })}`, 15_000);
    return ((await reply.json()) as { title?: string }).title?.trim();
  });
  return { videoUrl: null, caption: caption ?? "" };
}

async function findInstagram(link: string): Promise<Found> {
  const code = await resolveInstagram(link);
  if (!code) return { videoUrl: null, caption: "" };
  const post = await attempt("apify", () => apify(code));
  if (post?.videoUrl || post?.caption) return post;
  const caption = await attempt("instagram embed", async () => {
    const reply = await get(`https://www.instagram.com/p/${code}/embed/captioned/`, 15_000);
    return embedCaption(await reply.text());
  });
  return { videoUrl: null, caption: caption ?? "" };
}

async function apify(code: string): Promise<Found> {
  const token = process.env.APIFY_TOKEN;
  if (!token) throw new Error("APIFY_TOKEN is not set");
  const reply = await fetch(
    "https://api.apify.com/v2/acts/apify~instagram-scraper/run-sync-get-dataset-items?timeout=100",
    {
      method: "POST",
      headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
      body: JSON.stringify({
        directUrls: [`https://www.instagram.com/p/${code}/`],
        resultsType: "details",
        resultsLimit: 1,
        addParentData: false,
      }),
      signal: AbortSignal.timeout(110_000),
    },
  );
  if (!reply.ok) throw new Error(`HTTP ${reply.status}: ${(await reply.text()).slice(0, 200)}`);
  const [post] = (await reply.json()) as { videoUrl?: string; caption?: string }[];
  return { videoUrl: post?.videoUrl ?? null, caption: post?.caption?.trim() ?? "" };
}

/** The caption out of Instagram's embed page. */
export function embedCaption(page: string): string {
  const block = page.match(/<div class="Caption"[^>]*>([\s\S]*?)(?:<div class="CaptionComments"|<\/div>)/)?.[1] ?? "";
  const entities: Record<string, string> = { quot: '"', apos: "'", lt: "<", gt: ">", nbsp: " ", amp: "&" };
  return block
    .replace(/<a class="CaptionUsername"[\s\S]*?<\/a>/, "")
    .replace(/<br\s*\/?>/g, "\n")
    .replace(/<[^>]+>/g, "")
    .replace(/&(?:#(\d+)|#x([\da-f]+)|(\w+));/gi, (all, dec, hex, name) => {
      if (name) return entities[name] ?? all;
      const point = dec ? Number(dec) : parseInt(hex, 16);
      return point <= 0x10ffff ? String.fromCodePoint(point) : all;
    })
    .trim();
}

async function get(url: string, timeout: number): Promise<Response> {
  const reply = await fetch(url, { headers: HEADERS, signal: AbortSignal.timeout(timeout) });
  if (!reply.ok) throw new Error(`HTTP ${reply.status}`);
  return reply;
}

/** Reads a body, giving up past MAX_VIDEO_BYTES. */
export async function readCapped(reply: Response): Promise<Uint8Array> {
  const chunks: Uint8Array[] = [];
  let total = 0;
  for await (const chunk of reply.body ?? []) {
    total += chunk.byteLength;
    if (total > MAX_VIDEO_BYTES) throw new Error("the video is too large");
    chunks.push(chunk);
  }
  if (total === 0) throw new Error("empty video");
  return Buffer.concat(chunks);
}

/** Runs one way of getting something; a failure only means trying the next. */
async function attempt<T>(what: string, run: () => Promise<T>): Promise<T | null> {
  try {
    return await run();
  } catch (error) {
    console.warn(`${what} failed:`, error instanceof Error ? error.message : error);
    return null;
  }
}
