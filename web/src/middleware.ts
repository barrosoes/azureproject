import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";

export const config = {
  matcher: ["/((?!api|_next/static|_next/image|favicon.ico).*)"],
};

export async function middleware(req: NextRequest) {
  // Edge-safe: call internal API route (server) which has access to secrets.
  const url = req.nextUrl.clone();
  const apiUrl = req.nextUrl.clone();
  apiUrl.pathname = "/api/redirects";
  apiUrl.searchParams.set("path", url.pathname);

  try {
    const res = await fetch(apiUrl.toString(), {
      headers: { "x-redirects-check": "1" },
      cache: "no-store",
    });
    if (!res.ok) return NextResponse.next();
    const data = (await res.json()) as { redirect: null | { toUrl: string; statusCode: number } };

    if (!data.redirect) return NextResponse.next();
    const target = data.redirect.toUrl;
    const status = data.redirect.statusCode;

    return NextResponse.redirect(new URL(target, req.url), status);
  } catch {
    return NextResponse.next();
  }
}

