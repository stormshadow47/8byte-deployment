import { NextResponse } from "next/server";

export async function proxyBackendRequest(request: Request, path: string) {
  const backendUrl = (
    process.env.BACKEND_URL ?? "http://localhost:8000"
  ).replace(/\/+$/, "");

  const init: RequestInit = {
    method: request.method,
    cache: "no-store",
  };

  if (request.method !== "GET" && request.method !== "HEAD") {
    init.headers = { "Content-Type": "application/json" };
    init.body = await request.text();
  }

  try {
    const response = await fetch(`${backendUrl}${path}`, init);
    return new Response(await response.arrayBuffer(), {
      status: response.status,
      headers: {
        "Content-Type": response.headers.get("Content-Type") ?? "application/json",
      },
    });
  } catch {
    return NextResponse.json(
      { detail: "Backend request failed" },
      { status: 502 },
    );
  }
}
