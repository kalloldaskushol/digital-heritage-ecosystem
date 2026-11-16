import { bilingualIncludes } from '@/lib/i18n/translate';
import { adminHeritageRecords, editRecordHref, type RecordPillar } from "@/lib/admin-heritage-records";
import { aliAmjadKeaneBridgeRecord, cultureVaultRecords, foodVaultRecords, highlightRecords, irabatiPanthashalaRecord, placeVaultRecords, prithimpashaMonumentRecord, shahJalalMonumentRecord, sylhetiDhamailRecord } from "@/lib/heritage-data";
import { heritageImages, type HeritageImage, type HeritageImageKey } from "@/lib/heritage-images";

export type MediaUsage = Readonly<{ label: string; href: string; context: string }>;
export type AdminMediaRecord = Readonly<{
  key: HeritageImageKey; subject: string; pillar: RecordPillar; evidenceOnly: boolean;
  image: HeritageImage; format: "JPEG" | "PNG"; usages: readonly MediaUsage[]; recordHref?: string;
}>;
// Presentation labels only. Photographs and credits come from the unchanged media manifest.
// This is not a collection of uploads, an accession register or a verification system.
const subjects: readonly [HeritageImageKey, string, RecordPillar][] = [
  ["jaintapurRajbari", "Jaintapur Rajbari Ruins", "Places"],
  ["prithimpashaZamindarBari", "Prithimpasha Zamindar Bari", "Places"],
  ["shahJalalDargah", "Shah Jalal Dargah Complex", "Places"],
  ["keaneBridgeClock", "Ali Amjad’s Clock & Keane Bridge", "Places"],
  ["irabatiPanthashala", "Irabati Panthashala", "Places"],
  ["jaintapurMegaliths", "Jaintapur Megaliths", "Places"],
  ["gopalMishtyGhor", "Gopal Mishty Ghor", "Food"],
  ["sylhetiDhamail", "Sylheti Dhamail", "Culture"],
  ["sengKutSnem", "Khasi Seng Kut Snem", "Culture"],
];
const monuments = [prithimpashaMonumentRecord, shahJalalMonumentRecord, aliAmjadKeaneBridgeRecord, irabatiPanthashalaRecord];
function usagesFor(key: HeritageImageKey): MediaUsage[] {
  const src = heritageImages[key].src;
  const usages: MediaUsage[] = [];
  const add = (label: string, href: string, context: string) => {
    if (!usages.some((usage) => usage.href === href)) usages.push({ label, href, context });
  };
  if (highlightRecords.some((record) => record.media.kind === "image" && record.media.image.src === src)) add("Explore", "/", "Pilot highlight photograph");
  for (const [label, href, records] of [
    ["Places Vault", "/places", placeVaultRecords], ["Food Vault", "/food", foodVaultRecords], ["Culture Vault", "/culture", cultureVaultRecords],
  ] as const) if (records.some((record) => record.image.src === src)) add(label, href, "Vault card photograph");
  for (const record of monuments) {
    if (record.image.src === src) add(record.title, `/places/${record.id}`, "Heritage place detail photograph");
    if (record.connected.some((related) => related.image.src === src)) add(record.title, `/places/${record.id}`, "Related heritage photograph");
  }
  if (sylhetiDhamailRecord.image.src === src) add(sylhetiDhamailRecord.title, `/culture/${sylhetiDhamailRecord.id}`, "Culture detail photograph");
  if (sylhetiDhamailRecord.related.some((record) => record.image.src === src)) add(sylhetiDhamailRecord.title, `/culture/${sylhetiDhamailRecord.id}`, "Related culture photograph");
  for (const record of adminHeritageRecords.filter((record) => record.image.src === src)) {
    if (record.pillar === "Food" && record.href) add(record.fields.title, record.href, "Food candidate detail photograph");
    add(`${record.fields.title} — edit preview`, editRecordHref(record.id), "Existing record photograph; editing media is deferred");
  }
  if (key === "jaintapurMegaliths") add("Add evidence preview", "/add", "Sample evidence, not a published heritage record");
  if (adminHeritageRecords.some((record) => record.image.src === src)) add("Saved Heritage Registry", "/registry", "Shown only when its heritage record is bookmarked");
  return usages;
}
export const adminMediaRecords: readonly AdminMediaRecord[] = subjects.map(([key, subject, pillar]) => ({
  key, subject, pillar, evidenceOnly: key === "jaintapurMegaliths", image: heritageImages[key],
  format: heritageImages[key].src.split("?")[0].toLowerCase().endsWith(".png") ? "PNG" : "JPEG",
  usages: usagesFor(key), recordHref: adminHeritageRecords.find((record) => record.image.src === heritageImages[key].src)?.href,
}));
export const findAdminMedia = (key: string) => adminMediaRecords.find((record) => record.key === key);
export const mediaDetailHref = (key: HeritageImageKey) => `/admin/media-library/${key}`;
export function filterAdminMedia(search: string, pillar: "All" | RecordPillar) {
  const query = search.trim().toLocaleLowerCase();
  return adminMediaRecords.filter((record) => (pillar === "All" || record.pillar === pillar) &&
    (!query || [record.subject, record.image.alt].some((text) => bilingualIncludes(text, query))));
}
