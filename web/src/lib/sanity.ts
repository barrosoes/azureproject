import { createClient } from "@sanity/client";

function required(name: string): string {
  const v = process.env[name];
  if (!v) throw new Error(`Missing required env var: ${name}`);
  return v;
}

export const sanity = createClient({
  projectId: required("SANITY_PROJECT_ID"),
  dataset: required("SANITY_DATASET"),
  apiVersion: process.env.SANITY_API_VERSION || "2025-02-01",
  token: process.env.SANITY_READ_TOKEN,
  useCdn: process.env.NODE_ENV === "production",
});

