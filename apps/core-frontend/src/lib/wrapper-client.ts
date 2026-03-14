const BASE_URL = process.env.NEXT_PUBLIC_CORE_API || "http://localhost:8000";

export async function coreFetch(path: string, options: RequestInit = {}) {
  const res = await fetch(`${BASE_URL}${path}`, {
    ...options,
    headers: {
      "Content-Type": "application/json",
      ...(options.headers || {}),
    },
  });

  if (!res.ok) {
    throw new Error(`CORE API error: ${res.status}`);
  }

  return res.json();
}
