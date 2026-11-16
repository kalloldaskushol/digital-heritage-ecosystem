import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { ReviewQueueScreen } from "@/components/review-queue-screen";

export const metadata: Metadata = {
  title: "Review Queue",
  description: "Disconnected Sylhet pilot review queue with explicitly illustrative samples. No submissions or administrative permissions are connected.",
};

export default async function ReviewQueuePage({ searchParams }: {
  searchParams: Promise<{ [key: string]: string | string[] | undefined }>;
}) {
  const params = await searchParams;
  return <LocalizedContent><ReviewQueueScreen key={params.preview === "samples" ? "samples" : "disconnected"} samplePreview={params.preview === "samples"} /></LocalizedContent>;
}
