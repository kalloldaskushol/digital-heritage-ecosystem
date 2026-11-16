import { adminHeritageRecords, filterAdminRecords, initialRecordFilters, type RecordFilters } from "@/lib/admin-heritage-records";

export const verificationChecklist = [
  "Record details have been examined.",
  "Location information has been considered.",
  "Supporting information has been reviewed.",
  "Privacy and sensitive cultural information have been considered.",
] as const;
export const verificationOutcomes = ["Recommend verification", "Request more information", "Unable to verify"] as const;
export type VerificationOutcome = typeof verificationOutcomes[number];
export type VerificationPreview = Readonly<{
  recordId: string; outcome: VerificationOutcome; checks: readonly boolean[]; notes: string;
  purpose: "LOCAL_VERIFICATION_PREVIEW_ONLY";
}>;
export const verificationHref = (id: string) => `/admin/verification/${encodeURIComponent(id)}`;
export const initialVerificationFilters: RecordFilters = { ...initialRecordFilters };
// A view of existing non-authoritative records, not a queue or verification store.
// Keep the three mobile design examples first; include the other existing pilot records.
const firstIds = ["prithimpasha-zamindar-bari", "gopal-mishty-ghor-sylhet", "sylheti-dhamail"];
export const verificationRecords = [...firstIds.flatMap((id) => adminHeritageRecords.filter((record) => record.id === id)), ...adminHeritageRecords.filter((record) => !firstIds.includes(record.id))];
export function filterVerificationRecords(filters: RecordFilters) {
  const matched = new Set(filterAdminRecords(filters).map((record) => record.id));
  return verificationRecords.filter((record) => matched.has(record.id));
}
export function verificationPreviewError(outcome: VerificationOutcome | null) {
  return outcome ? "" : "Choose a proposed review outcome for this preview.";
}
export function createVerificationPreview(recordId: string, outcome: VerificationOutcome, checks: readonly boolean[], notes: string): VerificationPreview {
  return { recordId, outcome, checks: [...checks], notes: notes.trim(), purpose: "LOCAL_VERIFICATION_PREVIEW_ONLY" };
}
