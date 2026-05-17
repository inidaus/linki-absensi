import { supabase } from "./supabase";
import type { DashboardStats, LiveAttendanceRow } from "@/types/database";

const today = () => new Date().toISOString().slice(0, 10);

export async function getDashboardStats(): Promise<DashboardStats> {
  const [{ count: totalEmployees }, { count: presentToday }, { count: lateToday }, { count: pendingRequests }] = await Promise.all([
    supabase.from("employees").select("id", { count: "exact", head: true }).eq("is_active", true),
    supabase.from("attendance").select("id", { count: "exact", head: true }).eq("work_date", today()).not("check_in_at", "is", null),
    supabase.from("attendance").select("id", { count: "exact", head: true }).eq("work_date", today()).gt("late_minutes", 0),
    supabase.from("leave_requests").select("id", { count: "exact", head: true }).eq("status", "pending"),
  ]);

  return {
    totalEmployees: totalEmployees ?? 0,
    presentToday: presentToday ?? 0,
    lateToday: lateToday ?? 0,
    pendingRequests: pendingRequests ?? 0,
    absentToday: Math.max((totalEmployees ?? 0) - (presentToday ?? 0), 0),
  };
}

export async function getLiveAttendance(): Promise<LiveAttendanceRow[]> {
  const { data, error } = await supabase
    .from("attendance_logs")
    .select("id, kind, captured_at, status, distance_meters, employees(users(full_name), offices(name))")
    .order("captured_at", { ascending: false })
    .limit(20);

  if (error) throw error;

  return (data ?? []).map((row: any) => ({
    id: row.id,
    kind: row.kind,
    captured_at: row.captured_at,
    status: row.status,
    distance_meters: row.distance_meters,
    employee_name: row.employees?.users?.full_name ?? "-",
    office_name: row.employees?.offices?.name ?? "-",
  }));
}

export async function getWeeklyChart() {
  const { data, error } = await supabase
    .from("attendance")
    .select("work_date, late_minutes")
    .order("work_date", { ascending: true })
    .limit(120);
  if (error) throw error;

  const bucket = new Map<string, { date: string; hadir: number; telat: number }>();
  for (const row of data ?? []) {
    const value = bucket.get(row.work_date) ?? { date: row.work_date, hadir: 0, telat: 0 };
    value.hadir += 1;
    if ((row.late_minutes ?? 0) > 0) value.telat += 1;
    bucket.set(row.work_date, value);
  }
  return Array.from(bucket.values()).slice(-7);
}
