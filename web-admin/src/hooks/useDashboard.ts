import { useQuery } from "@tanstack/react-query";
import { getDashboardStats, getLiveAttendance, getWeeklyChart } from "@/services/dashboard";

export function useDashboardStats() {
  return useQuery({ queryKey: ["dashboard-stats"], queryFn: getDashboardStats, refetchInterval: 30_000 });
}

export function useLiveAttendance() {
  return useQuery({ queryKey: ["live-attendance"], queryFn: getLiveAttendance, refetchInterval: 10_000 });
}

export function useWeeklyChart() {
  return useQuery({ queryKey: ["weekly-chart"], queryFn: getWeeklyChart });
}
