import { bilingualIncludes } from '@/lib/i18n/translate';
import { findAdminRecord, editRecordHref, type RecordPillar } from "@/lib/admin-heritage-records";
import { findReviewSample, sampleReviewHref } from "@/lib/submission-review-preview";

export const activityCategories = ["All", "Record Edits", "Contribution Reviews"] as const;
export type ActivityCategory = typeof activityCategories[number];
export type ActivityChangeExample = Readonly<{ field: string; current: string; proposed: string }>;
export type ActivityTarget = Readonly<
  { kind: "record"; label: string; titleBangla: string; location: string; recordHref: string; editHref: string } |
  { kind: "sample-contribution"; label: string; sampleHref: string }
>;
export type ActivityExample = Readonly<{
  key: string; action: string; category: Exclude<ActivityCategory, "All">; pillar: RecordPillar;
  actor: "Example reviewer"; time: "Illustrative time"; target: ActivityTarget;
  changes: readonly ActivityChangeExample[]; note: string; purpose: "ILLUSTRATIVE_ACTIVITY_ONLY";
}>;
const estate = findAdminRecord("prithimpasha-zamindar-bari")!;
const placeSample = findReviewSample("example-place")!;
const cultureSample = findReviewSample("example-culture")!;
const common = { actor: "Example reviewer", time: "Illustrative time", purpose: "ILLUSTRATIVE_ACTIVITY_ONLY" } as const;
// Static interface examples, never actual audit entries. Do not consume review
// decisions, record-edit state, citizen drafts, identities or device storage here.
// Comparison text is deliberately generic, not a historical or access-hours claim.
export const activityExamples: readonly ActivityExample[] = [
  {
    ...common, key: "record-edit", action: "Record edit example", category: "Record Edits", pillar: estate.pillar,
    target: { kind: "record", label: estate.fields.title, titleBangla: estate.fields.titleBangla, location: estate.location, recordHref: estate.href!, editHref: editRecordHref(estate.id) },
    changes: [
      { field: "Short Description", current: "Example current description for a record edit.", proposed: "Example proposed description for review." },
      { field: "Visitor Etiquette", current: "Example current visitor guidance.", proposed: "Example proposed visitor guidance for review." },
    ],
    note: "Example note explaining a proposed wording change.",
  },
  {
    ...common, key: "contribution-review", action: "Contribution review example", category: "Contribution Reviews", pillar: placeSample.pillar,
    target: { kind: "sample-contribution", label: placeSample.title, sampleHref: sampleReviewHref(placeSample.key) }, changes: [],
    note: "Example note explaining how a contribution could be reviewed. No decision has been saved.",
  },
  {
    ...common, key: "request-changes", action: "Request-changes example", category: "Contribution Reviews", pillar: cultureSample.pillar,
    target: { kind: "sample-contribution", label: cultureSample.title, sampleHref: sampleReviewHref(cultureSample.key) }, changes: [],
    note: "Example note requesting clarification of a culture contribution. No request has been sent.",
  },
];
export const findActivityExample = (key: string) => activityExamples.find((example) => example.key === key);
export const activityDetailHref = (key: string) => `/admin/activity-audit/${encodeURIComponent(key)}`;
export function filterActivityExamples(search: string, category: ActivityCategory) {
  const query = search.trim().toLocaleLowerCase();
  return activityExamples.filter((example) => (category === "All" || example.category === category) &&
    (!query || [example.action, example.target.label, example.pillar, example.actor, example.target.kind === "record" ? example.target.titleBangla : ""].some((value) => bilingualIncludes(value, query))));
}
