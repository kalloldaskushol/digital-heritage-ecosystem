import { bilingualIncludes } from '@/lib/i18n/translate';
import { aliAmjadKeaneBridgeRecord, cultureVaultRecords, demoDataStatus, foodVaultRecords, irabatiPanthashalaRecord, placeVaultRecords, prithimpashaMonumentRecord, shahJalalMonumentRecord, sylhetiDhamailRecord } from "@/lib/heritage-data";
import type { HeritageImage } from "@/lib/heritage-images";

export type RecordPillar = "Places" | "Food" | "Culture";
export type ContentStatus = "Source Reviewed" | "Source Review Pending" | "Under Review";
export type EditableRecordFields = { title: string; titleBangla: string; description: string; historicalContext: string; visitingHours: string; conditions: string; etiquette: string; alt: string };
export type AdminHeritageRecord = Readonly<{
  id: string; pillar: RecordPillar; area: string; location: string; district: string; upazila: string; locality: string;
  status: ContentStatus; image: HeritageImage; imageFit: "contain" | "cover"; href?: string;
  fields: Readonly<EditableRecordFields>; dataStatus: typeof demoDataStatus;
}>;
const monuments = [prithimpashaMonumentRecord, shahJalalMonumentRecord, aliAmjadKeaneBridgeRecord, irabatiPanthashalaRecord];
// A read-only presentation projection of existing fixtures, never a registry or permission store.
// Unknown information remains empty. Submission workflow statuses are intentionally separate.
const emptyGuidance = { historicalContext: "", visitingHours: "", conditions: "", etiquette: "" };
export const adminHeritageRecords: readonly AdminHeritageRecord[] = [
  ...placeVaultRecords.map((record): AdminHeritageRecord => {
    const detail = monuments.find((item) => item.id === record.id)!;
    const locality = record.id === "prithimpasha-zamindar-bari" ? "Prithimpasha" : record.location.split(",")[0];
    return {
      id: record.id, pillar: "Places", area: record.area, location: record.location,
      district: record.area === "Kulaura" ? "Moulvibazar" : "Sylhet", upazila: record.area, locality,
      status: "Source Reviewed", image: record.image, imageFit: "cover", href: `/places/${record.id}`, dataStatus: demoDataStatus,
      fields: { title: record.title, titleBangla: detail.titleBangla, description: record.description, historicalContext: detail.historicalLineage.join("\n\n"), visitingHours: detail.visitingHours, conditions: detail.terrain, etiquette: detail.etiquette, alt: record.image.alt },
    };
  }),
  ...foodVaultRecords.map((record): AdminHeritageRecord => ({
    id: record.id, pillar: "Food", area: record.area, location: record.location, district: "Sylhet", upazila: record.area, locality: record.location,
    status: "Under Review", image: record.image, imageFit: record.imageFit, href: `/food/${record.id}`, dataStatus: demoDataStatus,
    fields: { ...emptyGuidance, title: record.title, titleBangla: "", description: record.description, alt: record.image.alt },
  })),
  ...cultureVaultRecords.map((record): AdminHeritageRecord => ({
    id: record.id, pillar: "Culture", area: record.area, location: record.location,
    district: record.area === "Moulvibazar" ? "Moulvibazar" : "", upazila: record.area === "Moulvibazar" ? "Kamalganj" : "", locality: "",
    status: record.verificationStatus === "SOURCE_REVIEW_PENDING" ? "Source Review Pending" : "Under Review",
    image: record.image, imageFit: "cover", href: record.id === sylhetiDhamailRecord.id ? `/culture/${record.id}` : undefined, dataStatus: demoDataStatus,
    fields: { ...emptyGuidance, historicalContext: record.id === sylhetiDhamailRecord.id ? sylhetiDhamailRecord.historicalContext : "", title: record.title, titleBangla: record.titleBangla, description: record.description, alt: record.image.alt },
  })),
];
export const contentStatuses: readonly ContentStatus[] = ["Source Reviewed", "Source Review Pending", "Under Review"];
export const recordAreas = [...new Set(adminHeritageRecords.map((record) => record.area))];
export type RecordFilters = { search: string; pillar: "All" | RecordPillar; area: string; status: "All" | ContentStatus };
export const initialRecordFilters: RecordFilters = { search: "", pillar: "All", area: "All", status: "All" };
export const findAdminRecord = (id: string) => adminHeritageRecords.find((record) => record.id === id);
export const editRecordHref = (id: string) => `/admin/heritage-records/${encodeURIComponent(id)}/edit`;
export function filterAdminRecords(filters: RecordFilters) {
  const query = filters.search.trim().toLocaleLowerCase();
  return adminHeritageRecords.filter((record) =>
    (filters.pillar === "All" || record.pillar === filters.pillar) &&
    (filters.area === "All" || record.area === filters.area) &&
    (filters.status === "All" || record.status === filters.status) &&
    (!query || [record.fields.title, record.fields.titleBangla, record.location].some((value) => bilingualIncludes(value, query))),
  );
}
export const editableFieldLabels: Record<keyof EditableRecordFields, string> = {
  title: "English Title", titleBangla: "Bangla Title", description: "Short Description", historicalContext: "Historical Context",
  visitingHours: "Access & Visiting Hours", conditions: "Site Conditions", etiquette: "Visitor Etiquette", alt: "Descriptive Alt Text",
};
export type RecordFieldChange = Readonly<{ field: keyof EditableRecordFields; label: string; current: string; proposed: string }>;
export function proposedRecordChanges(baseline: Readonly<EditableRecordFields>, proposed: EditableRecordFields): RecordFieldChange[] {
  return (Object.keys(editableFieldLabels) as (keyof EditableRecordFields)[]).flatMap((field) => baseline[field] === proposed[field] ? [] : [{ field, label: editableFieldLabels[field], current: baseline[field], proposed: proposed[field] }]);
}
export function recordPreviewErrors(fields: EditableRecordFields): Partial<Record<keyof EditableRecordFields, string>> {
  return { ...(!fields.title.trim() ? { title: "Enter an English title." } : {}), ...(!fields.description.trim() ? { description: "Enter a short description." } : {}) };
}
