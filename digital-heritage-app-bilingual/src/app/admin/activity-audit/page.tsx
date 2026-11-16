import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { ActivityAuditScreen } from "@/components/activity-audit-screen";
export const metadata: Metadata = { title: "Activity & Audit", description: "Activity logging is not connected. Browse separately labelled, read-only interface examples." };
export default function ActivityAuditPage() { return <LocalizedContent><ActivityAuditScreen /></LocalizedContent>; }
