export async function fetchDashboardOverview() {
  try {
    const res = await fetch("http://72.62.233.187:8080/read/v1/dashboard/overview", {
      cache: "no-store",
    });

    const json = await res.json();

    return json.data;

  } catch (error) {
    console.error("Dashboard API error:", error);
    return null;
  }
}
