import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { SubmissionStatusScreen } from "@/components/submission-status-screen";

export const metadata: Metadata = {
  title: "Submission Status",
  description: "Submission tracking is not connected in this pilot. Explore an explicitly illustrative review and publication workflow.",
};

export default function SubmissionStatusPage() {
  return <LocalizedContent><SubmissionStatusScreen /></LocalizedContent>;
}
