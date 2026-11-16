"use client";

import { useSyncExternalStore } from "react";
import { decodeSavedHeritage, isSavableHeritageId, SAVED_HERITAGE_KEY } from "@/lib/saved-heritage";

type SavedSnapshot = {
  ids: readonly string[];
  ready: boolean;
  storageAvailable: boolean;
};

const serverSnapshot: SavedSnapshot = { ids: [], ready: false, storageAvailable: true };
const changedEvent = "digital-heritage:saved-changed";
let cachedRaw: string | null | undefined;
let snapshot = serverSnapshot;

function getSnapshot(): SavedSnapshot {
  if (typeof window === "undefined") return serverSnapshot;
  try {
    const raw = window.localStorage.getItem(SAVED_HERITAGE_KEY);
    if (raw !== cachedRaw || !snapshot.ready) {
      cachedRaw = raw;
      snapshot = { ids: decodeSavedHeritage(raw), ready: true, storageAvailable: true };
    }
  } catch {
    if (!snapshot.ready || snapshot.storageAvailable) {
      snapshot = { ...snapshot, ready: true, storageAvailable: false };
    }
  }
  return snapshot;
}

function subscribe(onChange: () => void) {
  const onStorage = (event: StorageEvent) => {
    if (event.key === SAVED_HERITAGE_KEY || event.key === null) onChange();
  };
  window.addEventListener(changedEvent, onChange);
  window.addEventListener("storage", onStorage);
  return () => {
    window.removeEventListener(changedEvent, onChange);
    window.removeEventListener("storage", onStorage);
  };
}

function writeBookmarks(ids: readonly string[]): boolean {
  const raw = JSON.stringify({ version: 1, ids });
  let persisted = false;
  try {
    window.localStorage.setItem(SAVED_HERITAGE_KEY, raw);
    cachedRaw = raw;
    persisted = true;
  } catch {
    // Keep the in-memory collection usable when device storage is unavailable.
    // Leave cachedRaw unchanged so a failed write does not undo this snapshot.
  }
  snapshot = { ids, ready: true, storageAvailable: persisted };
  window.dispatchEvent(new Event(changedEvent));
  return persisted;
}

function toggleBookmark(id: string) {
  const current = getSnapshot().ids;
  const saved = !current.includes(id);
  if (!isSavableHeritageId(id)) return { saved: false, persisted: false };
  const ids = saved ? [...current, id] : current.filter((item) => item !== id);
  return { saved, persisted: writeBookmarks(ids) };
}

function removeBookmark(id: string) {
  return writeBookmarks(getSnapshot().ids.filter((item) => item !== id));
}

export function useSavedHeritage() {
  const state = useSyncExternalStore(subscribe, getSnapshot, () => serverSnapshot);
  return { bookmarks: state.ids, ready: state.ready, storageAvailable: state.storageAvailable, toggleBookmark, removeBookmark };
}
