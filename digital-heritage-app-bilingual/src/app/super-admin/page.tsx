import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { SuperAdminDashboardScreen } from "@/components/super-admin-directory-screens";
export const metadata: Metadata = { title: "Super Admin Dashboard" };
export default function Page() { return <LocalizedContent><SuperAdminDashboardScreen /></LocalizedContent>; }
