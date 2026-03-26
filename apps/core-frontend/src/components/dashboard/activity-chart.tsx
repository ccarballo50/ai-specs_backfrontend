"use client";

import { useEffect, useState } from "react";
import { Line } from "react-chartjs-2";
import {
  Chart as ChartJS,
  CategoryScale,
  LinearScale,
  PointElement,
  LineElement,
  Tooltip,
  Legend,
} from "chart.js";

ChartJS.register(
  CategoryScale,
  LinearScale,
  PointElement,
  LineElement,
  Tooltip,
  Legend,
);

export function ActivityChart() {
  const [dataPoints, setDataPoints] = useState<any[]>([]);

  useEffect(() => {
    fetch("/read/v1/dashboard/messages-timeseries")
      .then((res) => res.json())
      .then((json) => {
        setDataPoints(json.data || []);
      })
      .catch(() => setDataPoints([]));
  }, []);

  if (dataPoints.length === 0) {
    return <div style={{ marginTop: "20px" }}>Cargando datos...</div>;
  }

  const labels = dataPoints.map((d: any) =>
    new Date(d.day).toLocaleDateString("es-ES", {
      day: "2-digit",
      month: "2-digit",
    }),
  );

  const chartData = {
    labels,
    datasets: [
      {
        label: "Mensajes",
        data: dataPoints.map((d: any) => Number(d.messages_sent)),
      },
      {
        label: "Clientes",
        data: dataPoints.map((d: any) => Number(d.clients_contacted)),
      },
    ],
  };

  return (
    <div
      style={{
        background: "white",
        padding: "24px",
        borderRadius: "16px",
        marginTop: "32px",
        boxShadow: "0 2px 8px rgba(0,0,0,0.05)",
      }}
    >
      <h3
        style={{
          fontSize: "18px",
          fontWeight: 600,
          marginBottom: "16px",
        }}
      >
        Actividad últimos días
      </h3>

      <Line data={chartData} />
    </div>
  );
}
