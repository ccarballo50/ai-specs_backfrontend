export default async function DebugPage() {
  const res = await fetch(
    "https://directus.zonasazules.es/collections",
    {
      headers: {
        Authorization: `Bearer ${process.env.FRONTEND_PREVIEW_TOKEN}`,
      },
      cache: "no-store",
    }
  );

  const data = await res.json();

  return (
    <pre style={{ padding: 16 }}>
      {JSON.stringify(data, null, 2)}
    </pre>
  );
}
