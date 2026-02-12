import { NextResponse } from "next/server";
import { getRedirectRule } from "@/lib/redirects";

export async function GET(req: Request) {
  const url = new URL(req.url);
  const path = url.searchParams.get("path") || "/";

  const rule = await getRedirectRule(path);
  if (!rule) return NextResponse.json({ redirect: null }, { status: 200 });

  return NextResponse.json(
    { redirect: { toUrl: rule.toUrl, statusCode: rule.statusCode } },
    { status: 200 }
  );
}

