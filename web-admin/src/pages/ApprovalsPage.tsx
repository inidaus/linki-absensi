import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";

export function ApprovalsPage() {
  return (
    <div className="p-5">
      <Card>
        <CardHeader>
          <CardTitle>Approval</CardTitle>
          <CardDescription>Izin, cuti, sakit, dan revisi absensi.</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="rounded-md border p-8 text-center text-muted-foreground">Queue approval akan muncul di sini.</div>
        </CardContent>
      </Card>
    </div>
  );
}
