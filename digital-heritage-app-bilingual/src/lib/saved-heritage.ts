import { bilingualIncludes } from '@/lib/i18n/translate';
import {
  cultureVaultRecords,
  foodVaultRecords,
  placeVaultRecords,
} from "@/lib/heritage-data";
import type { HeritageImage } from "@/lib/heritage-images";

export const SAVED_HERITAGE_KEY = "digital-heritage-saved-heritage-v1";

export type SavedHeritageKind = "places" | "food" | "culture";
export type SavedHeritageFilter = "all" | SavedHeritageKind;

// A presentation projection of the existing non-authoritative pilot fixtures.
// Saving a record does not change its verification or media-rights status.
export type SavedHeritageRecord = {
  id: string;
  kind: SavedHeritageKind;
  category: string;
  title: string;
  titleBangla?: string;
  location: string;
  description: string;
  image: HeritageImage;
  imageFit: "cover" | "contain";
  href?: string;
};

export const savableHeritageRecords: SavedHeritageRecord[] = [
  ...placeVaultRecords.map((record): SavedHeritageRecord => ({
    ...record,
    kind: "places",
    imageFit: "cover",
    href: `/places/${record.id}`,
  })),
  ...foodVaultRecords.map((record): SavedHeritageRecord => ({
    ...record,
    kind: "food",
    href: `/food/${record.id}`,
  })),
  ...cultureVaultRecords.map((record): SavedHeritageRecord => ({
    ...record,
    kind: "culture",
    imageFit: "cover",
    href: record.id === "sylheti-dhamail" ? `/culture/${record.id}` : undefined,
  })),
];

const recordsById = new Map(savableHeritageRecords.map((record) => [record.id, record]));

export function isSavableHeritageId(id: string): boolean {
  return recordsById.has(id);
}

export function decodeSavedHeritage(raw: string | null): string[] {
  if (!raw) return [];
  try {
    const value: unknown = JSON.parse(raw);
    if (!value || typeof value !== "object" || !("version" in value) || value.version !== 1 || !("ids" in value) || !Array.isArray(value.ids)) {
      return [];
    }
    return [...new Set(value.ids.filter((id): id is string => typeof id === "string" && isSavableHeritageId(id)))];
  } catch {
    return [];
  }
}

export function getSavedHeritageRecords(ids: readonly string[]): SavedHeritageRecord[] {
  return ids.flatMap((id) => {
    const record = recordsById.get(id);
    return record ? [record] : [];
  });
}

export function filterSavedHeritage(
  records: readonly SavedHeritageRecord[],
  filter: SavedHeritageFilter,
  query: string,
): SavedHeritageRecord[] {
  const normalized = query.trim().toLocaleLowerCase();
  return records.filter((record) =>
    (filter === "all" || record.kind === filter) &&
    (!normalized || [record.title, record.titleBangla, record.category, record.location, record.description].some(
      (value) => bilingualIncludes(value, normalized),
    )),
  );
}
