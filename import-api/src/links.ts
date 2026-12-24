export type Source = "reel" | "tiktok";

const HOSTS: Record<string, Source> = { "instagram.com": "reel", "tiktok.com": "tiktok" };
const POST = /^\/(?!share\/)(?:[\w.]+\/)?(?:reels?|p|tv)\/([\w-]+)/;

/** 'reel' or 'tiktok', or null for a link we don't import. */
export function sourceOf(link: string): Source | null {
  if (!URL.canParse(link)) return null;
  const url = new URL(link);
  if (!/^https?:$/.test(url.protocol) || url.port || url.username) return null;
  for (const [domain, source] of Object.entries(HOSTS)) {
    if (url.hostname === domain || url.hostname.endsWith(`.${domain}`)) return source;
  }
  return null;
}

/** The code that names an Instagram post, or null for a link without one. */
export function instagramCode(link: string): string | null {
  return new URL(link).pathname.match(POST)?.[1] ?? null;
}

/**
 * The post's code, following Instagram's /share/ links to the post they stand
 * for. Never leaves instagram.com.
 */
export async function resolveInstagram(link: string): Promise<string | null> {
  for (let hop = 0; hop < 4; hop++) {
    const code = instagramCode(link);
    if (code) return code;
    const reply = await fetch(link, { redirect: "manual", signal: AbortSignal.timeout(10_000) }).catch(() => null);
    const target = reply?.headers.get("location");
    if (!target || !URL.canParse(target, link)) return null;
    link = new URL(target, link).toString();
    if (sourceOf(link) !== "reel") return null;
  }
  return null;
}
