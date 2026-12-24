import { readCapped } from "./download.js";

// Public by design: both ship in the app. Row-level security protects the data.
const DEFAULT_URL = "https://xvldxzbefmssctdxzioy.supabase.co";
const DEFAULT_KEY = "sb_publishable_O1TRwX7X1bscIV-AwZdjbQ_ypeCABst";

const BUCKET = "import-videos";

/**
 * The few calls we make, as the signed-in user. The server has no Supabase key
 * of its own, so row-level security and the daily limit apply to it as well.
 */
export class Supabase {
  constructor(private readonly token: string) {}

  /** Checks the token and the daily limit, and adds the import's row. */
  startImport(link: string | null, source: string, language: string): Promise<Response> {
    return this.call("POST", "/rest/v1/rpc/start_import", {
      link,
      link_source: source,
      recipe_language: language,
    });
  }

  async update(id: string, values: object): Promise<void> {
    const reply = await this.call("PATCH", `/rest/v1/recipe_imports?id=eq.${encodeURIComponent(id)}`, values);
    if (!reply.ok) throw new Error(`update: HTTP ${reply.status} ${(await reply.text()).slice(0, 200)}`);
  }

  async readVideo(path: string): Promise<Uint8Array> {
    const reply = await this.call("GET", `/storage/v1/object/authenticated/${BUCKET}/${path}`);
    if (!reply.ok) throw new Error(`video: HTTP ${reply.status}`);
    return readCapped(reply);
  }

  async deleteVideo(path: string): Promise<void> {
    const reply = await this.call("DELETE", `/storage/v1/object/${BUCKET}/${path}`);
    if (!reply.ok) throw new Error(`delete video: HTTP ${reply.status}`);
  }

  private call(method: string, path: string, body?: object): Promise<Response> {
    return fetch((process.env.SUPABASE_URL || DEFAULT_URL) + path, {
      method,
      headers: {
        apikey: process.env.SUPABASE_PUBLISHABLE_KEY || DEFAULT_KEY,
        Authorization: `Bearer ${this.token}`,
        ...(body && { "Content-Type": "application/json" }),
      },
      body: body && JSON.stringify(body),
      signal: AbortSignal.timeout(30_000),
    });
  }
}
