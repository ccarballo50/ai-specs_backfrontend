"use client";

import { useEffect, useState } from "react";
import { apiGet } from "../../lib/api/client";
type TenantDashboardRow = any;
type SystemHealthStatus = any;

type DashboardState = "LOADING" | "EMPTY" | "ERROR" | "SUCCESS";

export default function DashboardPage() {
  const [data, setData] = useState<TenantDashboardRow | null>(null);
  const [systemHealth, setSystemHealth] = useState<SystemHealthStatus | null>(
    null,
  );
  const [state, setState] = useState<DashboardState>("LOADING");
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  useEffect(() => {
    async function loadDashboard() {
      setState("LOADING");
      const response = await apiGet<TenantDashboardRow>(
        "/api/read/v1/tenant/dashboard",
      );

      if (response.success && response.data) {
        setData(response.data);
        setState("SUCCESS");
      } else if (response.success && !response.data) {
        setState("EMPTY");
      } else {
        setErrorMsg(response.error?.message || "An error occurred");
        setState("ERROR");
      }

      // Placeholder fetch for System Status (Simulation, decoupled)
      // In the future this will be await apiClient<SystemHealthStatus>("/api/health");
      setSystemHealth({
        status: "OPERATIONAL",
        last_checked: new Date().toISOString(),
        uptime: 99.99,
      });
    }

    loadDashboard();
  }, []);

  const renderBadge = (type: "health" | "circuit", value: string) => {
    let colorClass = "bg-gray-100 text-gray-800";
    if (value === "HEALTHY" || value === "CLOSED")
      colorClass = "bg-green-100 text-green-800";
    if (value === "DEGRADED" || value === "HALF_OPEN")
      colorClass = "bg-yellow-100 text-yellow-800";
    if (value === "CRITICAL" || value === "OPEN")
      colorClass = "bg-red-100 text-red-800";

    return (
      <span
        className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-semibold ${colorClass}`}
      >
        {type === "circuit" ? "Circuit: " : ""}
        {value}
      </span>
    );
  };

  const renderSystemStatus = () => {
    if (!systemHealth) return null;
    return (
      <div className="mt-8">
        <h3 className="text-base font-semibold leading-6 text-gray-900 border-b border-gray-200 pb-2">
          System Status
        </h3>
        <div className="mt-4 rounded-lg bg-white shadow flex items-center p-4">
          <div className="flex-1">
            <p className="text-sm font-medium text-gray-500">
              Global Core Platform
            </p>
            <div className="mt-1 flex items-center space-x-2">
              <span
                className={`h-3 w-3 rounded-full ${systemHealth.status === "OPERATIONAL" ? "bg-green-500" : "bg-red-500"}`}
              ></span>
              <span className="text-sm font-semibold text-gray-900">
                {systemHealth.status}
              </span>
            </div>
          </div>
          <div className="text-right">
            <p className="text-sm font-medium text-gray-500">Uptime</p>
            <p className="text-sm font-semibold text-gray-900">
              {systemHealth.uptime}%
            </p>
          </div>
        </div>
      </div>
    );
  };

  if (state === "LOADING") {
    return (
      <div className="flex flex-col items-center justify-center p-12 h-64">
        <svg
          className="h-8 w-8 animate-spin text-indigo-600"
          fill="none"
          viewBox="0 0 24 24"
        >
          <circle
            className="opacity-25"
            cx="12"
            cy="12"
            r="10"
            stroke="currentColor"
            strokeWidth="4"
          ></circle>
          <path
            className="opacity-75"
            fill="currentColor"
            d="M4 12a8 8 0 018-8v8H4z"
          ></path>
        </svg>
        <p className="mt-4 text-sm font-medium text-gray-500">
          Loading resilient dashboard metrics...
        </p>
      </div>
    );
  }

  if (state === "ERROR") {
    return (
      <div className="rounded-md bg-red-50 p-6 shadow-sm border border-red-200">
        <div className="flex">
          <svg
            className="h-6 w-6 text-red-400"
            fill="none"
            viewBox="0 0 24 24"
            strokeWidth="1.5"
            stroke="currentColor"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"
            />
          </svg>
          <div className="ml-3">
            <h3 className="text-sm font-medium text-red-800">
              Error retrieving dashboard data
            </h3>
            <div className="mt-2 text-sm text-red-700">
              <p>{errorMsg}</p>
            </div>
            <div className="mt-4">
              <button
                type="button"
                onClick={() => window.location.reload()}
                className="rounded-md bg-red-100 px-3 py-2 text-sm font-medium text-red-800 hover:bg-red-200 focus:outline-none focus:ring-2 focus:ring-red-600 focus:ring-offset-2"
              >
                Retry Operation
              </button>
            </div>
          </div>
        </div>
      </div>
    );
  }

  if (state === "EMPTY" || !data) {
    return (
      <div className="text-center rounded-lg bg-white p-12 shadow-sm border border-dashed border-gray-300">
        <svg
          className="mx-auto h-12 w-12 text-gray-400"
          fill="none"
          viewBox="0 0 24 24"
          strokeWidth="1.5"
          stroke="currentColor"
        >
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            d="M3 13.125C3 12.504 3.504 12 4.125 12h2.25c.621 0 1.125.504 1.125 1.125v6.75C7.5 20.496 6.996 21 6.375 21h-2.25A1.125 1.125 0 013 19.875v-6.75zM9.75 8.625c0-.621.504-1.125 1.125-1.125h2.25c.621 0 1.125.504 1.125 1.125v11.25c0 .621-.504 1.125-1.125 1.125h-2.25a1.125 1.125 0 01-1.125-1.125V8.625zM16.5 4.125c0-.621.504-1.125 1.125-1.125h2.25C20.496 3 21 3.504 21 4.125v15.75c0 .621-.504 1.125-1.125 1.125h-2.25a1.125 1.125 0 01-1.125-1.125V4.125z"
          />
        </svg>
        <h3 className="mt-2 text-sm font-semibold text-gray-900">
          No organizational data
        </h3>
        <p className="mt-1 text-sm text-gray-500">
          The current tenant has no operational data recorded.
        </p>
      </div>
    );
  }

  const kpis = [
    { name: "Total Clients", value: data.clients_total },
    { name: "Active Clients (7d)", value: data.clients_active_7d },
    {
      name: "Engagement Rate (7d)",
      value: `${(data.engagement_rate_7d * 100).toFixed(1)}%`,
    },
    { name: "Total Messages", value: data.messages_total },
    {
      name: "Delivery Success (24h)",
      value: `${(data.delivery_success_rate_24h * 100).toFixed(1)}%`,
    },
    { name: "Pending Messages", value: data.pending_messages },
  ];

  return (
    <div className="space-y-8">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between border-b border-gray-200 pb-5">
        <h2 className="text-2xl font-bold leading-7 text-gray-900 sm:truncate sm:text-3xl sm:tracking-tight">
          Tenant Overview
        </h2>
        <div className="mt-4 sm:ml-4 sm:mt-0 flex gap-2">
          {renderBadge("health", data.tenant_health_status)}
          {renderBadge("circuit", data.circuit_breaker_state)}
        </div>
      </div>

      <dl className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-3">
        {kpis.map((kpi) => (
          <div
            key={kpi.name}
            className="relative overflow-hidden rounded-lg bg-white px-4 pb-5 pt-5 shadow sm:px-6 sm:pt-6"
          >
            <dt>
              <p className="truncate text-sm font-medium text-gray-500">
                {kpi.name}
              </p>
            </dt>
            <dd className="mt-2 flex items-baseline pb-1">
              <p className="text-3xl font-semibold text-gray-900">
                {kpi.value}
              </p>
            </dd>
          </div>
        ))}
      </dl>

      {renderSystemStatus()}
    </div>
  );
}
