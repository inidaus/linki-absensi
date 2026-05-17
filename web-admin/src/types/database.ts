export type AttendanceStatus = "valid" | "outside_radius" | "face_invalid" | "device_invalid" | "late" | "manual_review";

export type DashboardStats = {
  totalEmployees: number;
  presentToday: number;
  lateToday: number;
  pendingRequests: number;
  absentToday: number;
};

export type LiveAttendanceRow = {
  id: string;
  employee_name: string;
  office_name: string;
  kind: "check_in" | "check_out";
  captured_at: string;
  status: AttendanceStatus;
  distance_meters: number | null;
};
