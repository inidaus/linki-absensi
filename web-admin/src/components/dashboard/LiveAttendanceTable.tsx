import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { useLiveAttendance } from "@/hooks/useDashboard";

export function LiveAttendanceTable() {
  const { data = [], isLoading } = useLiveAttendance();
  return (
    <Card>
      <CardHeader>
        <CardTitle>Live Attendance</CardTitle>
        <CardDescription>Aktivitas check in dan check out terbaru.</CardDescription>
      </CardHeader>
      <CardContent>
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="text-muted-foreground">
              <tr className="border-b">
                <th className="py-3 font-medium">Pegawai</th>
                <th className="py-3 font-medium">Lokasi</th>
                <th className="py-3 font-medium">Jenis</th>
                <th className="py-3 font-medium">Jarak</th>
                <th className="py-3 font-medium">Status</th>
              </tr>
            </thead>
            <tbody>
              {isLoading && <tr><td className="py-6 text-muted-foreground" colSpan={5}>Memuat data...</td></tr>}
              {!isLoading && data.length === 0 && <tr><td className="py-6 text-muted-foreground" colSpan={5}>Belum ada aktivitas.</td></tr>}
              {data.map((row) => (
                <tr key={row.id} className="border-b last:border-0">
                  <td className="py-3 font-medium">{row.employee_name}</td>
                  <td className="py-3">{row.office_name}</td>
                  <td className="py-3">{row.kind === "check_in" ? "Check In" : "Check Out"}</td>
                  <td className="py-3">{row.distance_meters ? `${Math.round(row.distance_meters)} m` : "-"}</td>
                  <td className="py-3"><Badge>{row.status}</Badge></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </CardContent>
    </Card>
  );
}
