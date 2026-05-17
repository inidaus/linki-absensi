import { AlertTriangle, CalendarCheck, Clock3, UserCheck, Users } from "lucide-react";
import { AttendanceChart } from "@/components/dashboard/AttendanceChart";
import { LiveAttendanceTable } from "@/components/dashboard/LiveAttendanceTable";
import { StatTile } from "@/components/dashboard/StatTile";
import { useDashboardStats } from "@/hooks/useDashboard";

export function DashboardPage() {
  const { data } = useDashboardStats();
  const stats = data ?? { totalEmployees: 0, presentToday: 0, lateToday: 0, pendingRequests: 0, absentToday: 0 };
  return (
    <div className="flex flex-col gap-5 p-5">
      <section className="grid gap-4 sm:grid-cols-2 xl:grid-cols-5">
        <StatTile title="Total pegawai" value={stats.totalEmployees} icon={Users} />
        <StatTile title="Hadir hari ini" value={stats.presentToday} icon={UserCheck} />
        <StatTile title="Telat" value={stats.lateToday} icon={Clock3} />
        <StatTile title="Izin pending" value={stats.pendingRequests} icon={CalendarCheck} />
        <StatTile title="Tidak hadir" value={stats.absentToday} icon={AlertTriangle} />
      </section>
      <section className="grid gap-5 xl:grid-cols-[1fr_1.25fr]">
        <AttendanceChart />
        <LiveAttendanceTable />
      </section>
    </div>
  );
}
