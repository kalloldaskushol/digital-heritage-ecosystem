import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { AdminRequestScreen } from "@/components/admin-request-screen";

export const metadata: Metadata = {
  title: "Request to Become Admin",
  description: "Preview an admin request for the Sylhet pilot. Nothing is submitted and no permissions are granted.",
};

export default function AdminRequestPage() {
  return <LocalizedContent><AdminRequestScreen /></LocalizedContent>;
}
