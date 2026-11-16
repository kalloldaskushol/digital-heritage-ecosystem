import { bilingualIncludes } from '@/lib/i18n/translate';
import { findAdminRecord, type RecordPillar } from "@/lib/admin-heritage-records";

export type TagFields = { name: string; banglaName: string; description: string };
export type NewTagFields = TagFields & { pillar: RecordPillar | "" };
export type TagExample = Readonly<{ id: string; pillar: RecordPillar; fields: Readonly<TagFields>; exampleRecordId: string; purpose: "ILLUSTRATIVE_TAG_ONLY" }>;
// Interface examples only. These associations never extend or mutate a record's
// taxonomy, classification, verification, publication, or access permissions.
export const tagExamples: readonly TagExample[] = [
  { id: "historic-estates", pillar: "Places", fields: { name: "Historic Estates", banglaName: "", description: "Example label for historic residential estates." }, exampleRecordId: "prithimpasha-zamindar-bari", purpose: "ILLUSTRATIVE_TAG_ONLY" },
  { id: "sweet-shops", pillar: "Food", fields: { name: "Sweet Shops", banglaName: "", description: "Example label for exploring local sweet-shop candidates." }, exampleRecordId: "gopal-mishty-ghor-sylhet", purpose: "ILLUSTRATIVE_TAG_ONLY" },
  { id: "folk-dance", pillar: "Culture", fields: { name: "Folk Dance", banglaName: "", description: "Example label for traditional dance practices." }, exampleRecordId: "sylheti-dhamail", purpose: "ILLUSTRATIVE_TAG_ONLY" },
];
export const tagPillars: readonly RecordPillar[] = ["Places", "Food", "Culture"];
export type TagFilters = { search: string; pillar: "All" | RecordPillar };
export const initialTagFilters: TagFilters = { search: "", pillar: "All" };
export const emptyNewTag: NewTagFields = { name: "", banglaName: "", description: "", pillar: "" };
export const tagHref = (id: string) => `/admin/tags/${encodeURIComponent(id)}`;
export const findTagExample = (id: string) => tagExamples.find((tag) => tag.id === id);
export const illustrativeTagRecord = (tag: TagExample) => findAdminRecord(tag.exampleRecordId);
export function filterTagExamples(filters: TagFilters) {
  const query = filters.search.trim().toLocaleLowerCase();
  return tagExamples.filter((tag) => (filters.pillar === "All" || tag.pillar === filters.pillar) && (!query || [tag.fields.name, tag.fields.banglaName, tag.fields.description, tag.pillar].some((value) => bilingualIncludes(value, query))));
}
export const tagFieldLabels: Record<keyof TagFields, string> = { name: "Tag Name", banglaName: "Bangla Name", description: "Description" };
export type TagChange = Readonly<{ field: keyof TagFields; label: string; current: string; proposed: string }>;
export function proposedTagChanges(baseline: Readonly<TagFields>, proposed: TagFields): readonly TagChange[] {
  return (Object.keys(tagFieldLabels) as (keyof TagFields)[]).flatMap((field) => baseline[field] === proposed[field] ? [] : [{ field, label: tagFieldLabels[field], current: baseline[field], proposed: proposed[field] }]);
}
export function tagNameError(fields: TagFields) { return fields.name.trim() ? "" : "Enter a tag name."; }
export function newTagErrors(fields: NewTagFields): Partial<Record<"name" | "pillar", string>> {
  return { ...(!fields.name.trim() ? { name: "Enter a tag name." } : {}), ...(!tagPillars.includes(fields.pillar as RecordPillar) ? { pillar: "Choose a pillar for this preview." } : {}) };
}
export type TagPreview = Readonly<{
  kind: "new"; fields: Readonly<TagFields>; pillar: RecordPillar; purpose: "LOCAL_TAG_PREVIEW_ONLY";
}> | Readonly<{
  kind: "edit"; tagId: string; changes: readonly TagChange[]; pillar: RecordPillar; purpose: "LOCAL_TAG_PREVIEW_ONLY";
}>;
export function createNewTagPreview(fields: NewTagFields): TagPreview {
  if (Object.keys(newTagErrors(fields)).length) throw new Error("A name and pillar are required for the local preview.");
  return { kind: "new", fields: { name: fields.name, banglaName: fields.banglaName, description: fields.description }, pillar: fields.pillar as RecordPillar, purpose: "LOCAL_TAG_PREVIEW_ONLY" };
}
export function createTagChangePreview(tag: TagExample, fields: TagFields): TagPreview {
  return { kind: "edit", tagId: tag.id, changes: proposedTagChanges(tag.fields, fields), pillar: tag.pillar, purpose: "LOCAL_TAG_PREVIEW_ONLY" };
}
