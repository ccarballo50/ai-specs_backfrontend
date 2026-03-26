type Props = {
  data: any;
};

export function KpiStrip({ data }: Props) {
  if (!data) return <div>Cargando métricas...</div>;

  return (
    <div
      style={{
        display: "grid",
        gridTemplateColumns: "repeat(5, 1fr)",
        gap: "16px",
        marginBottom: "24px",
      }}
    >
      <KPI label="Mensajes hoy" value={data.messages_today} />
      <KPI label="Mensajes mes" value={data.messages_month} />
      <KPI label="Clientes hoy" value={data.clients_contacted_today} />
      <KPI label="Clientes mes" value={data.clients_contacted_month} />
      <KPI label="Success %" value={data.success_rate + "%"} />
    </div>
  );
}

function KPI({ label, value }: any) {
  return (
    <div
      style={{
        background: "white",
        borderRadius: "16px",
        padding: "20px",
        boxShadow: "0 10px 25px rgba(0,0,0,0.05)",
        border: "1px solid #E5E7EB",
        transition: "transform 0.15s ease",
      }}
    >
      <div style={{ fontSize: "12px", color: "#6b7280" }}>{label}</div>
      <div style={{ fontSize: "24px", fontWeight: 600 }}>{value}</div>
    </div>
  );
}
