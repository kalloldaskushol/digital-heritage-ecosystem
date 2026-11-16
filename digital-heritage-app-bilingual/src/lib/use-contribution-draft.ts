"use client";

import { useSyncExternalStore } from "react";
import { CONTRIBUTION_DRAFT_CHANGED, CONTRIBUTION_DRAFT_KEY, decodeContributionDraft, type DraftReadResult } from "@/lib/contribution-draft";

type DraftSnapshot = DraftReadResult & { ready: boolean };
const serverSnapshot: DraftSnapshot = { draft: null, ready: false, storageAvailable: true, invalid: false };
let cachedRaw: string | null | undefined;
let snapshot = serverSnapshot;

function getSnapshot(): DraftSnapshot {
  if (typeof window === "undefined") return serverSnapshot;
  try {
    const raw = window.localStorage.getItem(CONTRIBUTION_DRAFT_KEY);
    if (raw !== cachedRaw || !snapshot.ready || !snapshot.storageAvailable) {
      cachedRaw = raw;
      const draft = decodeContributionDraft(raw);
      snapshot = { draft, ready: true, storageAvailable: true, invalid: raw !== null && draft === null };
    }
  } catch {
    if (!snapshot.ready || snapshot.storageAvailable) {
      snapshot = { draft: null, ready: true, storageAvailable: false, invalid: false };
    }
  }
  return snapshot;
}

function subscribe(onChange: () => void) {
  const onStorage = (event: StorageEvent) => {
    if (event.key === CONTRIBUTION_DRAFT_KEY || event.key === null) onChange();
  };
  window.addEventListener(CONTRIBUTION_DRAFT_CHANGED, onChange);
  window.addEventListener("storage", onStorage);
  return () => {
    window.removeEventListener(CONTRIBUTION_DRAFT_CHANGED, onChange);
    window.removeEventListener("storage", onStorage);
  };
}

export function useContributionDraft() {
  return useSyncExternalStore(subscribe, getSnapshot, () => serverSnapshot);
}
