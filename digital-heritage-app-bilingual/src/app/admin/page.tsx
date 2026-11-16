import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { AdminDashboardScreen } from "@/components/admin-dashboard-screen";

export const metadata: Metadata = {
  title: "Admin Dashboard",
  description: "Disconnected administrative workspace preview for the Sylhet pilot. Viewing this dashboard grants no permissions.",
};

export default function AdminDashboardPage() {
  return <LocalizedContent><AdminDashboardScreen /></LocalizedContent>;
}
