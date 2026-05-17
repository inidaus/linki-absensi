import { NavLink, Outlet } from "react-router";
import { Bell, Building2, CalendarDays, LayoutDashboard, Users } from "lucide-react";
import { Button } from "@/components/ui/button";

const items = [
  { to: "/", label: "Dashboard", icon: LayoutDashboard },
  { to: "/employees", label: "Pegawai", icon: Users },
  { to: "/approvals", label: "Approval", icon: CalendarDays },
  { to: "/offices", label: "Lokasi", icon: Building2 },
];

export function AdminLayout() {
  return (
    <div className="min-h-screen bg-background">
      <aside className="fixed inset-y-0 left-0 hidden w-64 border-r bg-card p-4 md:block">
        <div className="mb-8 flex items-center gap-3 px-2">
          <div className="grid size-10 place-items-center rounded-lg bg-primary text-primary-foreground font-bold">A</div>
          <div>
            <p className="font-semibold">Attendance</p>
            <p className="text-sm text-muted-foreground">Admin Console</p>
          </div>
        </div>
        <nav className="flex flex-col gap-1">
          {items.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              className={({ isActive }) =>
                `flex items-center gap-3 rounded-md px-3 py-2 text-sm font-medium ${isActive ? "bg-secondary text-foreground" : "text-muted-foreground hover:bg-secondary"}`
              }
            >
              <item.icon className="size-4" />
              {item.label}
            </NavLink>
          ))}
        </nav>
      </aside>
      <main className="md:pl-64">
        <header className="sticky top-0 z-10 flex h-16 items-center justify-between border-b bg-background/95 px-5 backdrop-blur">
          <div>
            <p className="text-sm text-muted-foreground">Asia/Jakarta</p>
            <h1 className="text-lg font-semibold">Dashboard Admin</h1>
          </div>
          <Button variant="outline" size="icon" aria-label="Notifikasi">
            <Bell className="size-4" />
          </Button>
        </header>
        <Outlet />
      </main>
    </div>
  );
}
