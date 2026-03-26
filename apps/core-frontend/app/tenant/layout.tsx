export default function TenantLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div style={{ padding: 20 }}>
      <h3>Tenant Console</h3>
      {children}
    </div>
  );
}
