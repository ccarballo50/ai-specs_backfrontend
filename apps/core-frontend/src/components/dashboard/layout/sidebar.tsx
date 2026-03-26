"use client";

type Props = {
  selected: string;
  onSelect: (view: string) => void;
};

export function Sidebar({ selected, onSelect }: Props) {
  const items = [
    { id: "overview", label: "Resumen" },
    { id: "activity", label: "Actividad" },
    { id: "engagement", label: "Engagement" },
    { id: "reliability", label: "Fiabilidad" },
  ];

  return (
    <div
      style={{
        width: "260px",
        background: "#0F172A",
        color: "white",
        padding: "24px",
        minHeight: "100vh",
        display: "flex",
        flexDirection: "column",
        justifyContent: "space-between",
      }}
    >
      <h2
        style={{
          marginBottom: "20px",
          fontWeight: 700,
          fontSize: "18px",
        }}
      >
        CORE Console
      </h2>

      {items.map((item) => (
        <div
          key={item.id}
          onClick={() => onSelect(item.id)}
          style={{
            padding: "12px 14px",
            borderRadius: "10px",
            marginBottom: "6px",
            cursor: "pointer",
            background: selected === item.id ? "#1E293B" : "transparent",
            fontWeight: selected === item.id ? 600 : 400,
            transition: "all 0.2s",
          }}
        >
          {item.label}
        </div>
      ))}
    </div>
  );
}
