import { apiGet } from "@/lib/api/client";

export default async function Page() {
  let data: any = null;
  let error: string | null = null;

  try {
    data = await apiGet("read/v1/tenant/dashboard");
  } catch (err: any) {
    error = err.message;
  }

  return (
    <main style={{ padding: 24, fontFamily: "sans-serif" }}>
      <h1>CORE Console</h1>

      {/* KPI BLOCK */}
      <section style={{ marginTop: 30 }}>
        <h2>KPIs</h2>

        <div style={{ display: "flex", gap: 20 }}>
          <KPI label="Active Users" value={data?.clients_active_7d} />
          <KPI label="Messages" value={data?.messages_total} />
          <KPI label="Engagement" value={data?.engagement_rate_7d} />
          <KPI label="Automation" value={data?.automation_rate} />
        </div>
      </section>

      {/* SYSTEM HEALTH */}
      <section style={{ marginTop: 40 }}>
        <h2>System Health</h2>

        <div style={{ display: "flex", gap: 20 }}>
          <KPI label="Delivery Rate" value={data?.delivery_success_rate_24h} />
          <KPI label="Pending" value={data?.pending_messages} />
          <KPI label="Breaker" value={data?.circuit_breaker_state} />
        </div>
      </section>

      {/* ERROR BLOCK */}
      {error && (
        <section style={{ marginTop: 40, color: "red" }}>
          <h2>Error</h2>
          <pre>{error}</pre>
        </section>
      )}

      {/* RAW DATA */}
      {data && (
        <section style={{ marginTop: 40 }}>
          <h2>Raw Data</h2>
          <pre>{JSON.stringify(data, null, 2)}</pre>
        </section>
      )}
    </main>
  );
}

function KPI({ label, value }: { label: string; value: any }) {
  return (
    <div
      style={{
        padding: 20,
        border: "1px solid #ccc",
        borderRadius: 8,
        minWidth: 150,
      }}
    >
      <div style={{ fontSize: 12, color: "#666" }}>{label}</div>
      <div style={{ fontSize: 20, fontWeight: "bold" }}>{value ?? "-"}</div>
    </div>
  );
}
