import { contributionLocations, contributionPillars, type ContributionDraft } from "@/lib/heritage-data";

export const CONTRIBUTION_DRAFT_KEY = "digital-heritage-contribution-draft-v1";
export const CONTRIBUTION_DRAFT_CHANGED = "digital-heritage:contribution-draft-changed";

export type DraftReadResult = {
  draft: ContributionDraft | null;
  storageAvailable: boolean;
  invalid: boolean;
};

// Keep the original plain-object storage format. Empty fields are valid in an
// unfinished draft, but malformed records must never become invented fixtures.
export function decodeContributionDraft(raw: string | null): ContributionDraft | null {
  if (raw === null) return null;
  try {
    const value: unknown = JSON.parse(raw);
    if (!value || typeof value !== "object" || Array.isArray(value)) return null;
    const data = value as Record<string, unknown>;
    if (!contributionPillars.some((pillar) => pillar.id === data.pillar)
      || !contributionLocations.some((location) => location.id === data.location)
      || typeof data.hasTraditionBearer !== "boolean") return null;
    for (const field of ["title", "landmark", "description", "traditionBearer"] as const) {
      if (typeof data[field] !== "string") return null;
    }
    // Ignore unrecognized fields; attachments, timestamps and submission status
    // are not part of this local draft contract.
    return {
      pillar: data.pillar as ContributionDraft["pillar"],
      title: data.title as string,
      location: data.location as string,
      landmark: data.landmark as string,
      description: data.description as string,
      hasTraditionBearer: data.hasTraditionBearer,
      traditionBearer: data.traditionBearer as string,
    };
  } catch {
    return null;
  }
}

export function readContributionDraft(): DraftReadResult {
  try {
    const raw = window.localStorage.getItem(CONTRIBUTION_DRAFT_KEY);
    const draft = decodeContributionDraft(raw);
    return { draft, storageAvailable: true, invalid: raw !== null && draft === null };
  } catch {
    return { draft: null, storageAvailable: false, invalid: false };
  }
}

export function saveContributionDraft(draft: ContributionDraft, replaceInvalid = false): boolean {
  try {
    const current = readContributionDraft();
    // An unreadable draft is left untouched unless the user explicitly saves
    // the replacement form. Navigation and autosave cannot destroy it.
    if (!current.storageAvailable || (current.invalid && !replaceInvalid)) return false;
    window.localStorage.setItem(CONTRIBUTION_DRAFT_KEY, JSON.stringify(draft));
    window.dispatchEvent(new Event(CONTRIBUTION_DRAFT_CHANGED));
    return true;
  } catch {
    return false;
  }
}

export function contributionLocationLabel(id: string): string {
  return contributionLocations.find((location) => location.id === id)?.label.split(" / ")[0] ?? "Location not selected";
}
