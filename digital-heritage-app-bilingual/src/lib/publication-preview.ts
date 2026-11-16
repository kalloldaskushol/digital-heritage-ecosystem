import { adminHeritageRecords, filterAdminRecords, initialRecordFilters, type RecordFilters } from "@/lib/admin-heritage-records";

export const publicationVisibilityOptions = [
  { value: "Public", description: "Intended for general public viewing." },
  { value: "Limited", description: "Intended for a defined audience; access rules are not configured." },
  { value: "Restricted", description: "Intended for controlled access to sensitive information." },
  { value: "Not Published", description: "Intended to remain outside public publication." },
] as const;
export type PublicationVisibility = typeof publicationVisibilityOptions[number]["value"];
export type PublicationPreview = Readonly<{
  recordId: string; visibility: PublicationVisibility; notes: string;
  purpose: "LOCAL_PUBLICATION_PREVIEW_ONLY";
}>;
export const publicationHref = (id: string) => `/admin/status/${encodeURIComponent(id)}/publication`;
export const initialPublicationFilters: RecordFilters = { ...initialRecordFilters };
// A read-only view, not a publication store: no current visibility is inferred
// from public demo pages, verification labels, or contribution review outcomes.
const firstIds = ["prithimpasha-zamindar-bari", "gopal-mishty-ghor-sylhet", "sylheti-dhamail"];
export const publicationRecords = [...firstIds.flatMap((id) => adminHeritageRecords.filter((record) => record.id === id)), ...adminHeritageRecords.filter((record) => !firstIds.includes(record.id))];
export function filterPublicationRecords(filters: RecordFilters) {
  const matched = new Set(filterAdminRecords(filters).map((record) => record.id));
  return publicationRecords.filter((record) => matched.has(record.id));
}
export function publicationPreviewError(visibility: PublicationVisibility | null) {
  return visibility ? "" : "Choose a proposed publication visibility for this preview.";
}
export function createPublicationPreview(recordId: string, visibility: PublicationVisibility, notes: string): PublicationPreview {
  return { recordId, visibility, notes: notes.trim(), purpose: "LOCAL_PUBLICATION_PREVIEW_ONLY" };
}
