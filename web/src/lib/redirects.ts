import { TableClient } from "@azure/data-tables";

type RedirectRule = {
  fromPath: string;
  toUrl: string;
  statusCode: number;
};

type CacheEntry = {
  expiresAtMs: number;
  rule: RedirectRule | null;
};

const cache = new Map<string, CacheEntry>();

const DEFAULT_TTL_MS = 60_000;

function getEnv(name: string): string {
  const v = process.env[name];
  if (!v) throw new Error(`Missing required env var: ${name}`);
  return v;
}

function normalizePath(pathname: string): string {
  if (!pathname.startsWith("/")) return `/${pathname}`;
  return pathname;
}

function getTableClient(): TableClient {
  const conn = getEnv("AZURE_STORAGE_CONNECTION_STRING");
  const tableName = process.env.AZURE_REDIRECTS_TABLE_NAME || "Redirects";
  return TableClient.fromConnectionString(conn, tableName);
}

function parseStatusCode(value: unknown): number {
  const n = typeof value === "number" ? value : Number(value);
  return n === 301 || n === 302 || n === 307 || n === 308 ? n : 302;
}

/**
 * Redirects table schema (recommended):
 * - PartitionKey: tenant (e.g., "example-practice")
 * - RowKey: fromPath (e.g., "/old")
 * - toUrl: string (e.g., "https://site/... or /new")
 * - statusCode: number (301/302/307/308)
 */
export async function getRedirectRule(fromPathRaw: string): Promise<RedirectRule | null> {
  const fromPath = normalizePath(fromPathRaw);
  const tenant = process.env.NEXT_PUBLIC_TENANT || "default";

  const now = Date.now();
  const cached = cache.get(fromPath);
  if (cached && cached.expiresAtMs > now) return cached.rule;

  const client = getTableClient();

  try {
    const entity = await client.getEntity<Record<string, unknown>>(tenant, fromPath);
    const rule: RedirectRule = {
      fromPath,
      toUrl: String(entity.toUrl || ""),
      statusCode: parseStatusCode(entity.statusCode),
    };

    const valid = rule.toUrl.length > 0;
    const result = valid ? rule : null;

    cache.set(fromPath, { expiresAtMs: now + DEFAULT_TTL_MS, rule: result });
    return result;
  } catch {
    // Not found or any transient issue: treat as no redirect (cached briefly).
    cache.set(fromPath, { expiresAtMs: now + DEFAULT_TTL_MS, rule: null });
    return null;
  }
}

