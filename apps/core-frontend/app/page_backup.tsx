<h1 style={{ color: "red" }}>CAMBIO REAL</h1>;

import { fetchDashboardOverview } from "../src/lib/dashboard-api";
import { KpiStrip } from "../src/components/dashboard/kpi-strip";

export default async function Page() {
  const data = await fetchDashboardOverview();

  return (
    <main
      style={{
        padding: "32px",
        background: "#f9fafb",
        minHeight: "100vh",
        fontFamily: "Inter, system-ui, sans-serif",
      }}
    >
      <div
        style={{
          maxWidth: "1200px",
          margin: "0 auto",
        }}
      >
        {/* HEADER */}
        <div style={{ marginBottom: "32px" }}>
          <h1
            style={{
              fontSize: "28px",
              fontWeight: 700,
              color: "#111827",
            }}
          >
            CORE Messaging Console
          </h1>

          <p
            style={{
              color: "#6b7280",
              marginTop: "4px",
            }}
          >
            Monitorización en tiempo real del sistema de mensajería
          </p>
        </div>

        {/* KPI */}
        <KpiStrip data={data} />
      </div>
    </main>
  );
}
