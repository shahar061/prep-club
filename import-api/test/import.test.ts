import { afterEach, beforeEach, expect, test, vi } from "vitest";

import { embedCaption } from "../src/download.js";
import { instagramCode, sourceOf } from "../src/links.js";
import { tidy, videoType } from "../src/recipe.js";
import { startImport } from "../src/start.js";

const REEL = "https://www.instagram.com/reel/abc-1/?igsh=x";
const VIDEO_PATH = "00000000-0000-0000-0000-0000000000a1/clip-1.mp4";
const MP4 = Buffer.from("\0\0\0\x20ftypisom rest", "latin1");
const ANSWER = {
  is_recipe: true,
  title: "  Lemon\norzo ",
  minutes: 40,
  portions: 6,
  difficulty: "easy",
  vegetarian: true,
  freezes: false,
  main_tag: "Pasta",
  ingredients: [
    { name: "Orzo", quantity: 400, unit: "g", aisle: "pantry", guessed: false },
    { name: "Salt", quantity: null, unit: "", aisle: "pantry", guessed: false },
  ],
  steps: ["Bake."],
};

type Call = { method: string; url: string; headers: Headers; body: any };
type Route = [match: string, reply: (call: Call) => Response];
let calls: Call[];

const supabase: Route[] = [
  ["/rpc/start_import", () => Response.json("import-1")],
  ["PATCH https://db.example/rest/v1/recipe_imports?id=eq.import-1", () => new Response(null, { status: 204 })],
  ["/object/authenticated/import-videos/", () => new Response(MP4)],
  ["DELETE https://db.example/storage/v1/object/import-videos/", () => Response.json({})],
];

/** Answers fetch from the first matching route; anything else is a dead host. */
function internet(...routes: Route[]) {
  vi.stubGlobal("fetch", async (url: string, init: RequestInit = {}) => {
    const body = typeof init.body === "string" ? JSON.parse(init.body) : undefined;
    const call = { method: init.method ?? "GET", url, headers: new Headers(init.headers), body };
    calls.push(call);
    const route = [...routes, ...supabase].find(([match]) => `${call.method} ${url}`.includes(match));
    if (!route) throw new TypeError("fetch failed");
    return route[1](call);
  });
}

const model = (content: unknown): Route => [
  "openrouter.ai",
  () => Response.json({ choices: [{ message: { content: JSON.stringify(content) } }] }),
];
const apify = (post: object): Route => ["api.apify.com", () => Response.json([post])];

async function post(body: unknown, headers: Record<string, string> = { Authorization: "Bearer user-token" }) {
  const request = new Request("https://api.example/api/imports", { method: "POST", headers, body: JSON.stringify(body) });
  const { response, work } = await startImport(request);
  await work?.();
  return response;
}

const updates = () => calls.filter((c) => c.method === "PATCH").map((c) => c.body);
const asked = () => calls.find((c) => c.url.includes("openrouter.ai"))!.body.messages;

beforeEach(() => {
  calls = [];
  vi.stubEnv("SUPABASE_URL", "https://db.example");
  vi.stubEnv("APIFY_TOKEN", "apify");
  vi.stubEnv("OPENROUTER_API_KEY", "key");
  for (const level of ["info", "warn", "error"] as const) vi.spyOn(console, level).mockImplementation(() => {});
});
afterEach(() => {
  vi.unstubAllGlobals();
  vi.unstubAllEnvs();
  vi.restoreAllMocks();
});

test("a reel becomes a draft", async () => {
  internet(
    apify({ videoUrl: "https://cdn.example/v.mp4", caption: "400g orzo" }),
    ["cdn.example", () => new Response(MP4)],
    model(ANSWER),
  );
  const response = await post({ url: REEL, language: "he" });
  expect([response.status, await response.json()]).toEqual([202, { id: "import-1" }]);

  const [start, scrape] = calls;
  expect(start!.body).toEqual({ link: REEL, link_source: "reel", recipe_language: "he" });
  expect(scrape!.body.directUrls).toEqual(["https://www.instagram.com/p/abc-1/"]);
  const [system, user] = asked();
  expect(system.content).toContain("in Hebrew");
  expect(user.content[0].text).toContain("400g orzo");
  expect(user.content[1].video_url.url).toBe(`data:video/mp4;base64,${MP4.toString("base64")}`);
  const { is_recipe: _, ...draft } = ANSWER;
  expect(updates()).toEqual([{ status: "watching" }, { status: "ready", draft: { ...draft, title: "Lemon orzo" } }]);
  // The user's token goes to Supabase and nowhere else.
  for (const call of calls) {
    expect(call.headers.get("authorization") === "Bearer user-token").toBe(call.url.startsWith("https://db.example/"));
  }
});

test("a TikTok goes through tikwm", async () => {
  internet(
    ["tikwm.com/api/", () => Response.json({ code: 0, data: { title: "Orzo", play: "/video/1.mp4" } })],
    ["GET https://www.tikwm.com/video/1.mp4", () => new Response(MP4)],
    model(ANSWER),
  );
  await post({ url: "https://vm.tiktok.com/xyz/" });
  expect(calls[0]!.body.link_source).toBe("tiktok");
  expect(asked()[1].content).toHaveLength(2);
  expect(updates().at(-1).status).toBe("ready");
});

test("when the video can't be had, the caption is enough", async () => {
  internet(["/embed/captioned/", () => new Response('<div class="Caption">400g orzo</div>')], model(ANSWER));
  await post({ url: REEL });
  expect(asked()[1].content).toEqual([{ type: "text", text: "Caption:\n400g orzo" }]);
  expect(updates().at(-1).status).toBe("ready");

  calls = [];
  internet(["tiktok.com/oembed", () => Response.json({ title: "Orzo" })], model(ANSWER));
  await post({ url: "https://www.tiktok.com/@a/video/1" });
  expect(updates().at(-1).status).toBe("ready");
});

test("share links are followed, but only within Instagram", async () => {
  const redirect = (to: string): Route => [
    "instagram.com/share/",
    () => new Response(null, { status: 302, headers: { location: to } }),
  ];
  internet(redirect("/reel/real1/"), apify({ caption: "x" }), model(ANSWER));
  await post({ url: "https://www.instagram.com/share/reel/s1" });
  expect(calls.find((c) => c.url.includes("apify"))!.body.directUrls).toEqual(["https://www.instagram.com/p/real1/"]);

  calls = [];
  internet(redirect("http://169.254.169.254/reel/x/"));
  await post({ url: "https://www.instagram.com/share/reel/s1" });
  expect(calls.some((c) => c.url.includes("169.254"))).toBe(false);
  expect(updates()).toEqual([{ status: "failed", error: "unavailable" }]);
});

test("a video file is read as the user and always deleted", async () => {
  internet(model(ANSWER));
  await post({ video: VIDEO_PATH });
  expect(calls[0]!.body).toEqual({ link: null, link_source: "manual", recipe_language: "en" });
  expect(updates().at(-1).status).toBe("ready");
  expect(calls.filter((c) => c.method === "DELETE")).toHaveLength(1);

  calls = [];
  internet(["/object/authenticated/", () => new Response("not a video")]);
  await post({ video: VIDEO_PATH });
  expect(updates()).toEqual([{ status: "failed", error: "unavailable" }]);
  expect(calls.filter((c) => c.method === "DELETE")).toHaveLength(1);
});

test("model trouble: glitches are retried, refusals are not", async () => {
  let tries = 0;
  const flaky: Route = [
    "openrouter.ai",
    (call) => (++tries < 3 ? Response.json({ error: { code: 503 } }) : model(ANSWER)[1](call)),
  ];
  internet(apify({ caption: "x" }), flaky);
  await post({ url: REEL });
  expect([tries, updates().at(-1).status]).toEqual([3, "ready"]);

  const refusals: [Route[1], string][] = [
    [() => new Response("{}", { status: 402 }), "no_credit"],
    [() => new Response("{}", { status: 401 }), "failed"],
    [model({ is_recipe: false })[1], "not_a_recipe"],
  ];
  for (const [reply, error] of refusals) {
    calls = [];
    internet(apify({ caption: "x" }), ["openrouter.ai", reply]);
    await post({ url: REEL });
    expect(calls.filter((c) => c.url.includes("openrouter"))).toHaveLength(1);
    expect(updates().at(-1)).toEqual({ status: "failed", error });
  }
});

test("refusals come before any work", async () => {
  internet();
  expect((await post({ url: REEL }, {})).status).toBe(401);
  for (const body of [null, [], {}, { url: "https://youtube.com/x" }, { url: 3 }, { video: "../other/clip.mp4" }]) {
    expect((await post(body)).status).toBe(400);
  }
  expect(calls).toEqual([]);
  for (const [status, message, expected] of [
    [401, "JWT expired", 401],
    [400, "too_many_imports", 429],
    [500, "?", 502],
  ] as const) {
    internet(["/rpc/start_import", () => Response.json({ message }, { status })]);
    expect((await post({ url: REEL })).status).toBe(expected);
  }
  expect(updates()).toEqual([]);
});

test("only Instagram and TikTok links", () => {
  expect(sourceOf(REEL)).toBe("reel");
  expect(sourceOf("https://vm.tiktok.com/xyz/")).toBe("tiktok");
  for (const link of [
    "https://evilinstagram.com/reel/a",
    "https://instagram.com.evil.com/reel/a",
    "https://instagram.com@169.254.169.254/reel/a",
    "https://instagram.com:8080/reel/a",
    "file:///etc/passwd",
    "instagram.com/reel/a",
  ]) {
    expect(sourceOf(link), link).toBeNull();
  }
  expect(instagramCode("https://www.instagram.com/some.cook/reel/abc/")).toBe("abc");
  expect(instagramCode("https://www.instagram.com/share/reel/abc")).toBeNull();
});

test("odd answers are fitted to the table", () => {
  const draft = tidy({
    ...ANSWER,
    title: "x".repeat(500),
    minutes: 0,
    portions: 5000,
    difficulty: "chef",
    main_tag: "",
    ingredients: [{ name: "Oil", quantity: -1, aisle: "spices" }, { name: " " }, "junk"],
    steps: ["", 3, "Stir."],
  });
  expect(draft).toMatchObject({ minutes: 30, portions: 20, difficulty: "easy", main_tag: null, steps: ["Stir."] });
  expect(draft.title).toHaveLength(120);
  expect(draft.ingredients).toEqual([{ name: "Oil", quantity: null, unit: "", aisle: "other", guessed: false }]);
  expect(() => tidy({ ...ANSWER, ingredients: [] })).toThrow("not_a_recipe");
});

test("reading captions and video types", () => {
  const page =
    '<div class="Caption"><a class="CaptionUsername" href="x">cook</a><br />Lemon &amp; orzo &#x1F34B;<br/>400g ' +
    '<a href="y">#dinner</a><div class="CaptionComments">View all</div></div>';
  expect(embedCaption(page)).toBe("Lemon & orzo 🍋\n400g #dinner");
  expect(embedCaption("<html></html>")).toBe("");
  expect(videoType(MP4)).toBe("video/mp4");
  expect(videoType(Buffer.from("\0\0\0\x14ftypqt  ", "latin1"))).toBe("video/mov");
  expect(videoType(Buffer.from("<html>"))).toBeNull();
});
