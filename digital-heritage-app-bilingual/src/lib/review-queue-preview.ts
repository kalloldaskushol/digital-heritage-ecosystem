import { bilingualIncludes } from '@/lib/i18n/translate';
import { demoDataStatus } from "@/lib/heritage-data";

export const reviewStatuses = ["Submitted", "Under Review", "Changes Requested", "Approved", "Rejected"] as const;
export type ReviewStatus = typeof reviewStatuses[number];
export type QueuePillar = "Food" | "Places" | "Culture";
export type ReviewQueueSample = Readonly<{
  key: string;
  title: string;
  pillar: QueuePillar;
  location: "Sylhet Pilot";
  status: ReviewStatus;
  description: string;
  note: string;
  purpose: "ILLUSTRATIVE_WORKFLOW_ONLY";
  dataStatus: typeof demoDataStatus;
}>;

// Fictional UI examples, not heritage records, citizen drafts or actual submissions.
// Keys are internal React keys, never tracking identifiers. No identities, dates,
// geographic assignments, reviewer decisions or verified heritage claims are stored.
export const reviewQueueSamples: readonly ReviewQueueSample[] = [
  { key: "example-place", title: "Example place contribution", pillar: "Places", location: "Sylhet Pilot", status: "Submitted", description: "Illustrative place documentation and supporting evidence for the review interface.", note: "Example stage: awaiting initial review", purpose: "ILLUSTRATIVE_WORKFLOW_ONLY", dataStatus: demoDataStatus },
  { key: "example-food", title: "Example food contribution", pillar: "Food", location: "Sylhet Pilot", status: "Under Review", description: "Illustrative food documentation and supporting evidence for the review interface.", note: "Example stage: information being considered", purpose: "ILLUSTRATIVE_WORKFLOW_ONLY", dataStatus: demoDataStatus },
  { key: "example-culture", title: "Example cultural contribution", pillar: "Culture", location: "Sylhet Pilot", status: "Changes Requested", description: "Illustrative cultural documentation and supporting evidence for the review interface.", note: "Example stage: clarification requested", purpose: "ILLUSTRATIVE_WORKFLOW_ONLY", dataStatus: demoDataStatus },
];

export type QueueFilters = { search: string; pillar: "All" | QueuePillar; status: "All" | ReviewStatus; area: string };
export const defaultQueueFilters: QueueFilters = { search: "", pillar: "All", status: "All", area: "all" };

export function filterReviewQueue(samples: readonly ReviewQueueSample[], filters: QueueFilters) {
  const query = filters.search.trim().toLocaleLowerCase();
  return samples.filter((sample) =>
    (filters.pillar === "All" || sample.pillar === filters.pillar) &&
    (filters.status === "All" || sample.status === filters.status) &&
    // Regional examples are deliberately not attributed to a specific upazila.
    (filters.area === "all" || filters.area === "sylhet-pilot") &&
    (!query || [sample.title, sample.pillar, sample.location, sample.status, sample.description].some((value) => bilingualIncludes(value, query)))
  );
}
