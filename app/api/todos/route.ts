import { proxyBackendRequest } from "@/lib/backend-proxy";

export function GET(request: Request) {
  return proxyBackendRequest(request, "/api/todos");
}

export function POST(request: Request) {
  return proxyBackendRequest(request, "/api/todos");
}
