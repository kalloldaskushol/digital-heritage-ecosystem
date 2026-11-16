import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { MySubmissionsScreen } from "@/components/my-submissions-screen";

export const metadata: Metadata = {
  title: "My Submissions",
  description: "Continue your locally saved heritage draft. Submission tracking is not connected in this pilot.",
};

export default function MySubmissionsPage() {
  return <LocalizedContent><MySubmissionsScreen /></LocalizedContent>;
}
