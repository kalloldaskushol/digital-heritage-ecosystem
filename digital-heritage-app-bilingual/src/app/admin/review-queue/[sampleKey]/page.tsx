import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { SubmissionReviewScreen } from "@/components/submission-review-screen";
import { reviewQueueSamples } from "@/lib/review-queue-preview";
import { findReviewSample } from "@/lib/submission-review-preview";

export const metadata: Metadata = {
  title: "Submission Review",
  description: "Illustrative contribution review and decision preview. No live submission, administrative permission or publication action is connected.",
};

export function generateStaticParams() {
  return reviewQueueSamples.map((sample) => ({ sampleKey: sample.key }));
}

export default async function SubmissionReviewPage({ params }: { params: Promise<{ sampleKey: string }> }) {
  const { sampleKey } = await params;
  const sample = findReviewSample(sampleKey);
  if (!sample) notFound();
  return <LocalizedContent><SubmissionReviewScreen key={sample.key} sample={sample} /></LocalizedContent>;
}
