"use client";

import { useEffect, useState } from "react";
import { coreFetch } from "../lib/wrapper-client";
import {
  Chart as ChartJS,
  CategoryScale,
  LinearScale,
  BarElement,
  Title,
  Tooltip,
  Legend,
} from "chart.js";
import { Bar } from "react-chartjs-2";

ChartJS.register(
  CategoryScale,
  LinearScale,
  BarElement,
  Title,
  Tooltip,
  Legend,
);

export default function MetricsChart() {
  const [data, setData] = useState<any>(null);

  useEffect(() => {
    async function load() {
      try {
        const res = await coreFetch("/read/v1/tenant/dashboard");

        const tenants = res.data;

        setData({
          labels: tenants.map((t: any) => t.tenant_id),
          datasets: [
            {
              label: "Messages Total",
              data: tenants.map((t: any) => Number(t.messages_total)),
              backgroundColor: "rgba(54, 162, 235, 0.5)",
            },
          ],
        });
      } catch (e) {
        console.error(e);
      }
    }

    load();
  }, []);

  if (!data) return <p>Loading metrics...</p>;

  return <Bar data={data} />;
}
