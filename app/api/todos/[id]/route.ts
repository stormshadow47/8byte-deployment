import { proxyBackendRequest } from "@/lib/backend-proxy";

type RouteContext = {
  params: Promise<{ id: string }>;
};

export async function PUT(request: Request, context: RouteContext) {
  const { id } = await context.params;
  return proxyBackendRequest(request, `/api/todos/${encodeURIComponent(id)}`);
}

export async function DELETE(request: Request, context: RouteContext) {
  const { id } = await context.params;
  return proxyBackendRequest(request, `/api/todos/${encodeURIComponent(id)}`);
}
