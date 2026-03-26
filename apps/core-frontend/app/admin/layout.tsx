import Link from "next/link";

export default function AdminLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div style={{ display: "flex", minHeight: "100vh" }}>
      <aside
        style={{
          width: 240,
          background: "#0f172a",
          color: "white",
          padding: 20,
        }}
      >
        <h3>CORE Console</h3>

        <div
          style={{
            marginTop: 20,
            display: "flex",
            flexDirection: "column",
            gap: 10,
          }}
        >
          <Link href="/admin/dashboard">Dashboard</Link>
          <Link href="/admin/reliability">Reliability</Link>
          <Link href="/admin/tenants">Tenants</Link>
        </div>
      </aside>

      <main style={{ flex: 1, padding: 20 }}>{children}</main>
    </div>
  );
}
