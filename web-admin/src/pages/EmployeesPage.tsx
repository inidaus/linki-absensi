import { Search, UserPlus } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";

export function EmployeesPage() {
  return (
    <div className="flex flex-col gap-5 p-5">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h2 className="text-2xl font-bold">Manajemen Pegawai</h2>
          <p className="text-muted-foreground">CRUD pegawai, divisi, jabatan, shift, dan device trust.</p>
        </div>
        <Button><UserPlus className="size-4" /> Tambah Pegawai</Button>
      </div>
      <Card>
        <CardHeader>
          <CardTitle>Daftar Pegawai</CardTitle>
          <CardDescription>Hubungkan form ini ke Edge Function admin-create-user agar register tetap aman.</CardDescription>
        </CardHeader>
        <CardContent className="flex flex-col gap-4">
          <div className="relative max-w-md">
            <Search className="pointer-events-none absolute left-3 top-3 size-4 text-muted-foreground" />
            <Input className="pl-9" placeholder="Cari pegawai" />
          </div>
          <div className="rounded-md border p-8 text-center text-muted-foreground">Belum ada data yang cocok.</div>
        </CardContent>
      </Card>
    </div>
  );
}
