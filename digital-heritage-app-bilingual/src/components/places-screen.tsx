"use client";

import { bilingualIncludes } from '@/lib/i18n/translate';
import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { Icon, type IconName } from "@/components/icon";
import { LocationScopeSheet } from "@/components/location-scope-sheet";
import { useSavedHeritage } from "@/lib/use-saved-heritage";
import {
  locationScopes,
  placeVaultRecords,
  type LocationScope,
} from "@/lib/heritage-data";

const navItems: {
  label: string;
  icon: IconName;
  href?: string;
  active?: boolean;
}[] = [
  { label: "Explore", icon: "home", href: "/" },
  { label: "Places", icon: "building", href: "/places", active: true },
  { label: "Map", icon: "map" },
  { label: "Add", icon: "plus", href: "/add" },
  { label: "Registry", icon: "archive", href: "/registry" },
];

type VaultMode = "heritage" | "tourism";
type AreaFilter = "All" | LocationScope["area"];

export function PlacesScreen() {
  const [mode, setMode] = useState<VaultMode>("heritage");
  const [area, setArea] = useState<AreaFilter>("All");
  const [query, setQuery] = useState("");
  const [searchOpen, setSearchOpen] = useState(false);
  const { bookmarks, toggleBookmark: toggleSavedBookmark } = useSavedHeritage();
  const [toast, setToast] = useState("");
  const [selectedScope, setSelectedScope] = useState<LocationScope>(
    locationScopes[0],
  );
  const [isLocationOpen, setIsLocationOpen] = useState(false);

  const filteredPlaces = useMemo(() => {
    if (mode === "tourism") return [];
    const normalized = query.trim().toLocaleLowerCase();
    return placeVaultRecords.filter((record) => {
      const matchesArea = area === "All" || record.area === area;
      const matchesSearch =
        !normalized ||
        [record.title, record.category, record.location, record.description].some(
          (value) => bilingualIncludes(value, normalized),
        );
      return matchesArea && matchesSearch;
    });
  }, [area, mode, query]);

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 2500);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const selectMode = (nextMode: VaultMode) => {
    setMode(nextMode);
    if (nextMode === "tourism") {
      setToast("Tourism Vault records will be added in a later step.");
    }
  };

  const toggleBookmark = (id: string, title: string) => {
    const { saved, persisted } = toggleSavedBookmark(id);
    setToast(
      !saved
        ? `${title} removed from your prototype registry.`
        : persisted
          ? `${title} saved to your prototype registry.`
          : `${title} saved temporarily. Device storage is unavailable.`,
    );
  };

  const notifyComingSoon = (label: string) => {
    setToast(`${label} will be available in a later build step.`);
  };

  return (
    <LocalizedContent><div className="min-h-screen overflow-x-clip bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1180px] overflow-x-clip bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-17 items-center justify-between gap-3 px-3 py-2.5 sm:px-5 lg:px-8">
            <Link href="/" className="flex min-w-0 items-center gap-2.5 rounded-lg focus-visible:outline-3">
              <Image
                src="/images/heritage-logo.png"
                alt="Digital Heritage Ecosystem emblem"
                width={40}
                height={40}
                className="h-9 w-9 shrink-0 object-contain"
                priority
              />
              <span className="min-w-0">
                <span className="block truncate text-[15px] font-bold leading-tight tracking-[-0.02em] sm:text-base">
                  Digital Heritage Ecosystem
                </span>
                <span className="font-bangla block truncate text-[11px] font-semibold leading-4 text-terracotta">
                  বাংলাদেশের ঐতিহ্য · Places Vault
                </span>
              </span>
            </Link>

            <nav aria-label="Primary" className="hidden items-center gap-1 md:flex">
              {navItems.map((item) =>
                item.href ? (
                  <Link
                    key={item.label}
                    href={item.href}
                    aria-current={item.active ? "page" : undefined}
                    className={`flex min-h-11 items-center rounded-lg px-3 text-sm font-semibold transition-colors ${
                      item.active
                        ? "bg-heritage-soft text-heritage"
                        : item.label === "Add"
                          ? "text-terracotta hover:bg-[#fff0ec]"
                          : "text-[#626963] hover:bg-[#f3f5f4] hover:text-heritage"
                    }`}
                  >
                    {item.label}
                  </Link>
                ) : (
                  <button
                    key={item.label}
                    type="button"
                    onClick={() => notifyComingSoon(item.label)}
                    className={`min-h-11 rounded-lg px-3 text-sm font-semibold transition-colors ${
                      item.label === "Add"
                        ? "text-terracotta hover:bg-[#fff0ec]"
                        : "text-[#626963] hover:bg-[#f3f5f4] hover:text-heritage"
                    }`}
                  >
                    {item.label}
                  </button>
                ),
              )}
            </nav>

            <div className="flex shrink-0 items-center gap-1.5">
              <button
                type="button"
                onClick={() => setSearchOpen((open) => !open)}
                aria-expanded={searchOpen}
                aria-controls={searchOpen ? "vault-search-panel" : undefined}
                aria-label="Search archive"
                className="grid h-11 w-11 place-items-center rounded-xl bg-[#f3f5f8] text-[#344039] hover:bg-[#e7ebe8]"
              >
                <Icon name={searchOpen ? "x" : "search"} className="h-5 w-5" />
              </button>
              <Link
                href="/profile"
                aria-label="Open profile"
                className="grid h-11 w-11 place-items-center rounded-xl bg-[#0d2f23] text-white hover:bg-heritage focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"
              >
                <Icon name="user" className="h-5 w-5" />
              </Link>
            </div>
          </div>

          <div className="flex items-center justify-between gap-2 border-t border-[#f0f1f0] px-3 py-1.5 sm:px-5 lg:px-8">
            <button
              type="button"
              onClick={() => setIsLocationOpen(true)}
              aria-haspopup="dialog"
              className="flex min-h-9 min-w-0 items-center gap-1.5 rounded-lg px-1.5 text-left text-[11px] font-semibold text-[#3c4740] hover:bg-[#f4f6f4]"
            >
              <Icon name="location" className="h-4 w-4 shrink-0 text-terracotta" />
              <span className="truncate">
                {selectedScope.division} · {selectedScope.area}
              </span>
              <Icon name="chevron-down" className="h-3.5 w-3.5 shrink-0" />
            </button>
            <span className="shrink-0 rounded-md bg-[#eef1f5] px-2 py-1 font-mono text-[9px] font-semibold uppercase tracking-[0.12em] text-[#6b7470]">
              Pilot v1.0
            </span>
          </div>

          {searchOpen ? (
            <div id="vault-search-panel" className="border-t border-[#eef0ef] px-3 py-2.5 sm:px-5 lg:px-8">
              <label htmlFor="vault-search" className="sr-only">
                Search Places Vault
              </label>
              <div className="relative">
                <Icon name="search" className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#667069]" />
                <input
                  id="vault-search"
                  type="search"
                  autoFocus
                  value={query}
                  onChange={(event) => setQuery(event.target.value)}
                  placeholder="Search preserved places..."
                  className="h-11 w-full rounded-xl border border-[#dfe4e0] bg-[#f8faf8] pl-10 pr-4 text-xs text-ink placeholder:text-[#8c948f]"
                />
              </div>
            </div>
          ) : null}
        </header>

        <main className="min-w-0 space-y-4 px-3 pb-28 pt-3 sm:px-5 md:space-y-6 md:pb-14 lg:px-8">
          <section aria-label="Vault selection" className="grid grid-cols-2 gap-2.5">
            <button
              type="button"
              onClick={() => selectMode("heritage")}
              aria-pressed={mode === "heritage"}
              className={`min-h-14 rounded-2xl px-2 py-2.5 text-center shadow-sm transition-colors ${
                mode === "heritage"
                  ? "bg-[#111827] text-white"
                  : "border border-[#e3e6e4] bg-white text-[#4d5550]"
              }`}
            >
              <span className="flex items-center justify-center gap-1.5 text-xs font-bold sm:text-sm">
                <Icon name="building" className="h-[18px] w-[18px]" /> Heritage Vault
              </span>
              <span className={`mt-0.5 block font-mono text-[9px] sm:text-[10px] ${mode === "heritage" ? "text-[#cbd1ce]" : "text-muted"}`}>
                38 Preserved Sites
              </span>
            </button>
            <button
              type="button"
              onClick={() => selectMode("tourism")}
              aria-pressed={mode === "tourism"}
              className={`min-h-14 rounded-2xl px-2 py-2.5 text-center shadow-sm transition-colors ${
                mode === "tourism"
                  ? "bg-terracotta text-white"
                  : "border border-[#e3e6e4] bg-white text-[#4d5550]"
              }`}
            >
              <span className="flex items-center justify-center gap-1.5 text-xs font-bold sm:text-sm">
                <Icon name="compass" className="h-[18px] w-[18px]" /> Tourism Vault
              </span>
              <span className={`mt-0.5 block font-mono text-[9px] sm:text-[10px] ${mode === "tourism" ? "text-[#ffe1d7]" : "text-muted"}`}>
                21 Scenic Spots
              </span>
            </button>
          </section>

          <section aria-labelledby="area-filter-title" className="min-w-0 space-y-2">
            <div className="flex items-center justify-between gap-3 px-1">
              <h1 id="area-filter-title" className="text-[11px] font-semibold text-[#59615c] sm:text-xs">
                Filter by Area
              </h1>
              <button type="button" onClick={() => setArea("All")} className="min-h-11 px-1 font-mono text-[10px] font-semibold text-terracotta">
                All Upazilas
              </button>
            </div>
            <div className="hide-scrollbar -mx-3 flex gap-2 overflow-x-auto px-3 pb-1 sm:-mx-5 sm:px-5 lg:mx-0 lg:px-0">
              {(["All", ...locationScopes.map((scope) => scope.area)] as AreaFilter[]).map(
                (filter) => (
                  <button
                    key={filter}
                    type="button"
                    onClick={() => setArea(filter)}
                    aria-pressed={area === filter}
                    className={`min-h-11 shrink-0 rounded-full px-4 text-[11px] font-semibold transition-colors ${
                      area === filter
                        ? "bg-[#111827] text-white"
                        : "border border-[#e1e5e2] bg-white text-[#5e6761] hover:bg-[#f4f6f4]"
                    }`}
                  >
                    {filter === "All" ? "All (38)" : filter}
                  </button>
                ),
              )}
            </div>
          </section>

          {filteredPlaces.length ? (
            <section aria-label="Heritage places" className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
              {filteredPlaces.map((record) => {
                const bookmarked = bookmarks.includes(record.id);
                const recordHref = {
                  "prithimpasha-zamindar-bari":
                    "/places/prithimpasha-zamindar-bari",
                  "shah-jalal-dargah-complex":
                    "/places/shah-jalal-dargah-complex",
                  "ali-amjad-clock-keane-bridge":
                    "/places/ali-amjad-clock-keane-bridge",
                  "irabati-panthashala": "/places/irabati-panthashala",
                }[record.id];
                return (
                  <article key={record.id} className="flex min-w-0 flex-col rounded-[22px] border border-[#e8ebe9] bg-white p-3.5 shadow-[0_4px_18px_rgba(27,67,50,0.05)]">
                    <div className="relative h-48 overflow-hidden rounded-xl md:h-52 xl:h-44">
                      <Image src={record.image.src} alt={record.image.alt} fill sizes="(max-width: 767px) 100vw, (max-width: 1279px) 50vw, 25vw" className="object-cover" />
                      <span className={`absolute left-3 top-3 rounded-lg px-2.5 py-1 font-mono text-[9px] font-semibold text-white shadow-sm ${record.badgeTone === "terracotta" ? "bg-[#a23e18]/90" : "bg-[#111827]/90"}`}>
                        {record.category}
                      </span>
                    </div>
                    <div className="mt-3 flex items-start justify-between gap-3">
                      <h2 className="font-serif text-lg font-bold leading-6 text-[#1b2430] sm:text-xl">{record.title}</h2>
                      <button
                        type="button"
                        onClick={() => toggleBookmark(record.id, record.title)}
                        aria-label={`${bookmarked ? "Remove" : "Save"} ${record.title}`}
                        aria-pressed={bookmarked}
                        className={`grid h-11 w-11 shrink-0 place-items-center rounded-full ${bookmarked ? "bg-heritage text-white" : "bg-[#eff4ff] text-[#26322b]"}`}
                      >
                        <Icon name="bookmark" className={`h-5 w-5 ${bookmarked ? "fill-current" : ""}`} />
                      </button>
                    </div>
                    <p className="mt-1 flex items-start gap-1.5 text-[10px] font-medium text-[#68716b] sm:text-[11px]">
                      <Icon name="location" className="mt-0.5 h-4 w-4 shrink-0 text-terracotta" /> {record.location}
                    </p>
                    <p className="mt-3 flex-1 text-xs leading-5 text-[#656e68] sm:text-[13px]">{record.description}</p>
                    {recordHref ? (
                      <Link href={recordHref} className="mt-3 flex min-h-11 items-center justify-center gap-2 rounded-xl border border-[#e0e4e1] bg-[#fafbfa] px-4 text-xs font-bold text-[#28312c] hover:bg-[#f1f4f2]">
                        <Icon name="book-open" className="h-4 w-4" /> Explore Record
                      </Link>
                    ) : (
                      <button type="button" onClick={() => notifyComingSoon(record.title)} className="mt-3 flex min-h-11 items-center justify-center gap-2 rounded-xl border border-[#e0e4e1] bg-[#fafbfa] px-4 text-xs font-bold text-[#28312c] hover:bg-[#f1f4f2]">
                        <Icon name="book-open" className="h-4 w-4" /> Explore Record
                      </button>
                    )}
                  </article>
                );
              })}
            </section>
          ) : (
            <section aria-live="polite" className="rounded-[22px] border border-dashed border-[#cfd6d1] bg-white px-5 py-10 text-center">
              <span className="mx-auto grid h-12 w-12 place-items-center rounded-full bg-heritage-soft text-heritage"><Icon name="compass" className="h-5 w-5" /></span>
              <h2 className="mt-3 font-serif text-lg font-bold">{mode === "tourism" ? "Tourism Vault coming later" : "No places found"}</h2>
              <p className="mx-auto mt-1 max-w-md text-xs leading-5 text-muted">
                {mode === "tourism" ? "This delivery reproduces the supplied heritage list; tourism records are reserved for a later build step." : "Try another area or search term from the current prototype collection."}
              </p>
              <button type="button" onClick={() => { setMode("heritage"); setArea("All"); setQuery(""); }} className="mt-4 min-h-11 rounded-xl bg-heritage px-5 text-xs font-semibold text-white">Show heritage places</button>
            </section>
          )}

          <div className="sticky bottom-20 z-20 flex justify-center pt-2 md:bottom-4">
            <button type="button" onClick={() => notifyComingSoon("Map view")} className="flex min-h-12 items-center gap-2 rounded-full bg-[#111827] px-5 text-xs font-bold text-white shadow-lg hover:bg-black">
              <Icon name="map" className="h-5 w-5 text-[#ffb59c]" />
              Switch to Map View (Coming Later)
              <span className="h-2 w-2 rounded-full bg-[#fe8357]" />
            </button>
          </div>
        </main>

        <nav aria-label="Mobile primary" className="fixed inset-x-3 bottom-2 z-30 mx-auto flex max-w-[430px] items-stretch rounded-2xl border border-[#e2e6e3] bg-white/96 p-1.5 shadow-[0_12px_30px_rgba(22,35,28,0.14)] backdrop-blur-md md:hidden">
          {navItems.map((item) =>
            item.href ? (
              <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium ${item.active ? "text-[#17221b]" : item.label === "Add" ? "text-terracotta" : "text-[#8b928e]"}`}>
                <span className={`grid h-7 w-7 place-items-center rounded-full ${item.label === "Add" ? "bg-[#fff0ec]" : ""}`}><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>
                {item.label}
              </Link>
            ) : (
              <button key={item.label} type="button" onClick={() => notifyComingSoon(item.label)} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium ${item.label === "Add" ? "text-terracotta" : "text-[#8b928e]"}`}>
                <span className={`grid h-7 w-7 place-items-center rounded-full ${item.label === "Add" ? "bg-[#fff0ec]" : ""}`}><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>
                {item.label}
              </button>
            ),
          )}
        </nav>
      </div>

      {isLocationOpen ? (
        <LocationScopeSheet selectedScope={selectedScope} onClose={() => setIsLocationOpen(false)} onSelect={(scope) => { setSelectedScope(scope); setArea(scope.area); setIsLocationOpen(false); setToast(`Survey scope changed to ${scope.area}.`); }} />
      ) : null}

      <div aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-22 z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs font-semibold text-white shadow-xl transition-all duration-200 md:bottom-6 ${toast ? "translate-y-0 opacity-100" : "translate-y-3 opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
