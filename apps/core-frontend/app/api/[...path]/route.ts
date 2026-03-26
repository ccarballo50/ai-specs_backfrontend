import { NextRequest } from "next/server";

const WRAPPER_URL = "http://core_wrapper:8080";

async function handler(
  req: NextRequest,
  context: { params: Promise<{ path: string[] }> }
) {
  const { path } = await context.params;

  const url = `${WRAPPER_URL}/${path.join("/")}`;

  const response = await fetch(url, {
    method: req.method,
    headers: {
      "content-type": "application/json",
    },
    body: req.method !== "GET" ? await req.text() : undefined,
  });

  const data = await response.text();

  return new Response(data, {
    status: response.status,
    headers: {
      "content-type": response.headers.get("content-type") || "application/json",
    },
  });
}

export { handler as GET, handler as POST, handler as PUT, handler as DELETE };
