import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";

export function OfficesPage() {
  return (
    <div className="p-5">
      <Card>
        <CardHeader>
          <CardTitle>Lokasi Kantor</CardTitle>
          <CardDescription>Kelola multi lokasi kantor dan radius absensi.</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="rounded-md border p-8 text-center text-muted-foreground">Map dan form radius siap disambungkan ke tabel offices.</div>
        </CardContent>
      </Card>
    </div>
  );
}
