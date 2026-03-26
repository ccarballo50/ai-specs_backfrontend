"use client";

import { useState } from "react";
import { Sidebar } from "./sidebar";

export function DashboardShell({ childrenMap }: any) {
  const [view, setView] = useState("overview");

  const content = childrenMap[view];

  return (
    <div style={{ display: "flex" }}>
      <Sidebar selected={view} onSelect={setView} />

      <div
        style={{
          flex: 1,
          padding: "32px",
          background: "#f9fafb",
          minHeight: "100vh",
        }}
      >
        {content}
      </div>
    </div>
  );
}
