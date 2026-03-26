import { KpiStrip } from "../kpi-strip";
import { ActivityChart } from "../activity-chart";
import { fetchDashboardOverview } from "../../../lib/dashboard-api";

export async function OverviewView() {
  const data = await fetchDashboardOverview();

  return (
    <>
      <h1>Resumen</h1>
      <KpiStrip data={data} />
      <ActivityChart />
    </>
  );
}
