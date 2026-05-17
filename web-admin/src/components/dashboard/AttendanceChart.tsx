import { Bar, BarChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { useWeeklyChart } from "@/hooks/useDashboard";

export function AttendanceChart() {
  const { data = [], isLoading } = useWeeklyChart();
  return (
    <Card>
      <CardHeader>
        <CardTitle>Grafik Mingguan</CardTitle>
        <CardDescription>Perbandingan hadir dan telat tujuh hari terakhir.</CardDescription>
      </CardHeader>
      <CardContent>
        <div className="h-72">
          {isLoading ? (
            <div className="h-full rounded-md bg-muted" />
          ) : (
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={data}>
                <CartesianGrid strokeDasharray="3 3" vertical={false} />
                <XAxis dataKey="date" tickLine={false} axisLine={false} />
                <YAxis tickLine={false} axisLine={false} />
                <Tooltip />
                <Bar dataKey="hadir" fill="hsl(var(--primary))" radius={[6, 6, 0, 0]} />
                <Bar dataKey="telat" fill="hsl(var(--muted-foreground))" radius={[6, 6, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          )}
        </div>
      </CardContent>
    </Card>
  );
}
