import { waitUntil } from "@vercel/functions";

import { startImport } from "../src/start.js";

/** Starts an import and answers at once; the work goes on after the reply. */
export async function POST(request: Request): Promise<Response> {
  const { response, work } = await startImport(request);
  if (work) waitUntil(work());
  return response;
}
