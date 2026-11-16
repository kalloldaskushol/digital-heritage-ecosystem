import { reviewQueueSamples } from "@/lib/review-queue-preview";

export const reviewChecklist = [
  "Details are sufficiently clear.",
  "Location information is consistent.",
  "Supporting evidence has been examined.",
  "Privacy and sensitive cultural information have been considered.",
] as const;

export const reviewDecisions = {
  approve: { action: "Approve Contribution", status: "Approved", color: "bg-heritage text-white", icon: "check" },
  changes: { action: "Request Changes", status: "Changes Requested", color: "bg-[#ffdbcf] text-[#822801]", icon: "edit" },
  reject: { action: "Reject Contribution", status: "Rejected", color: "bg-[#e0e8fc] text-[#a31d1d]", icon: "x" },
} as const;
export type ReviewDecision = keyof typeof reviewDecisions;
export type ReviewDecisionPreview = Readonly<{
  decision: ReviewDecision;
  feedback: string;
  checks: readonly boolean[];
  purpose: "ILLUSTRATIVE_WORKFLOW_ONLY";
}>;

export const sampleReviewHref = (key: string) => `/admin/review-queue/${encodeURIComponent(key)}`;
export const findReviewSample = (key: string) => reviewQueueSamples.find((sample) => sample.key === key);

// These are interaction rules for an in-memory demonstration, not server approval policy.
// Checklist selections are optional and never establish verification.
export function decisionFeedbackError(decision: ReviewDecision, feedback: string) {
  if (decision === "approve" || feedback.trim()) return "";
  return decision === "changes" ? "Enter a reason for requesting changes." : "Enter a reason for rejecting the contribution.";
}
