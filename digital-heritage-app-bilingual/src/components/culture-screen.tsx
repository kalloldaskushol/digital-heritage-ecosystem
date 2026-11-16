"use client";

import { bilingualIncludes } from '@/lib/i18n/translate';
import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { Icon, type IconName } from "@/components/icon";
import { useSavedHeritage } from "@/lib/use-saved-heritage";
import {
  cultureVaultRecords,
  type CultureVaultRecord,
} from "@/lib/heritage-data";

const navItems: { label: string; icon: IconName; href?: string; active?: boolean }[] = [
  { label: "Explore", icon: "home", href: "/", active: true },
  { label: "Places", icon: "building", href: "/places" },
  { label: "Map", icon: "map" },
  { label: "Add", icon: "plus", href: "/add" },
  { label: "Registry", icon: "archive", href: "/registry" },
];

const classifications = [
  "All Culture",
  "Living Folklore",
  "Festivals",
  "Community Traditions",
  "Traditional Craft",
] as const;

const areas = ["All Areas", "Sylhet Region", "Moulvibazar"] as const;

type ClassificationFilter = (typeof classifications)[number];
type AreaFilter = (typeof areas)[number];

function statusLabel(status: CultureVaultRecord["verificationStatus"]) {
  return status === "SOURCE_REVIEW_PENDING" ? "Source Review Pending" : "Under Review";
}

export function CultureScreen() {
  const [query, setQuery] = useState("");
  const [classification, setClassification] = useState<ClassificationFilter>("All Culture");
  const [area, setArea] = useState<AreaFilter>("All Areas");
  const { bookmarks, toggleBookmark: toggleSavedBookmark } = useSavedHeritage();
  const [toast, setToast] = useState("");

  const filteredRecords = useMemo(() => {
    const normalized = query.trim().toLocaleLowerCase();
    return cultureVaultRecords.filter((record) => {
      const matchesClassification =
        classification === "All Culture" || record.classification === classification;
      const matchesArea = area === "All Areas" || record.area === area;
      const matchesQuery =
        !normalized ||
        [record.title, record.titleBangla, record.category, record.location, record.description].some(
          (value) => bilingualIncludes(value, normalized),
        );
      return matchesClassification && matchesArea && matchesQuery;
    });
  }, [area, classification, query]);

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 2500);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const resetFilters = () => {
    setQuery("");
    setClassification("All Culture");
    setArea("All Areas");
  };

  const notifyComingSoon = (label: string) => {
    setToast(`${label} will be available in a later build step.`);
  };

  const toggleBookmark = (record: CultureVaultRecord) => {
    const { saved, persisted } = toggleSavedBookmark(record.id);
    setToast(
      !saved
        ? `${record.title} removed from your prototype registry.`
        : persisted
          ? `${record.title} saved to your prototype registry.`
          : `${record.title} saved temporarily. Device storage is unavailable.`,
    );
  };

  return (
    <LocalizedContent><div className="min-h-screen overflow-x-clip bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1180px] overflow-x-clip bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-17 items-center justify-between gap-3 px-3 py-2.5 sm:px-5 lg:px-8">
            <div className="flex min-w-0 items-center gap-2">
              <Link href="/" aria-label="Back to Explore" className="grid h-11 w-11 shrink-0 place-items-center rounded-xl text-[#344039] hover:bg-[#f2f4f3]"><Icon name="arrow-left" className="h-5 w-5" /></Link>
              <Link href="/" className="flex min-w-0 items-center gap-2.5 rounded-lg focus-visible:outline-3">
                <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={40} height={40} className="h-9 w-9 shrink-0 object-contain" priority />
                <span className="min-w-0"><span className="block truncate font-serif text-lg font-bold leading-tight text-heritage">Culture</span><span className="font-bangla block truncate text-[11px] font-semibold leading-4 text-terracotta">বাংলাদেশের ঐতিহ্য</span></span>
              </Link>
            </div>

            <nav aria-label="Primary" className="hidden items-center gap-1 md:flex">
              {navItems.map((item) => item.href ? (
                <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-11 items-center rounded-lg px-3 text-sm font-semibold transition-colors ${item.active ? "bg-heritage-soft text-heritage" : item.label === "Add" ? "text-terracotta hover:bg-[#fff0ec]" : "text-[#626963] hover:bg-[#f3f5f4] hover:text-heritage"}`}>{item.label}</Link>
              ) : (
                <button key={item.label} type="button" onClick={() => notifyComingSoon(item.label)} className="min-h-11 rounded-lg px-3 text-sm font-semibold text-[#626963] hover:bg-[#f3f5f4] hover:text-heritage">{item.label}</button>
              ))}
            </nav>

            <Link href="/profile" aria-label="Open profile" className="grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-[#0d2f23] text-white hover:bg-heritage focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="user" className="h-5 w-5" /></Link>
          </div>
          <div className="flex items-center justify-between gap-3 border-t border-[#f0f1f0] px-3 py-1.5 sm:px-5 lg:px-8">
            <Link href="/" className="flex min-h-9 items-center gap-1.5 rounded-lg px-1.5 text-[11px] font-semibold text-[#3c4740] hover:bg-[#f4f6f4]"><Icon name="arrow-left" className="h-3.5 w-3.5" />Explore</Link>
            <span className="rounded-md bg-[#eef1f5] px-2 py-1 font-mono text-[9px] font-semibold uppercase tracking-[0.12em] text-[#6b7470]">Archive · BD-SYL</span>
          </div>
        </header>

        <main className="min-w-0 space-y-5 px-3 pb-28 pt-3 sm:px-5 md:pb-14 lg:px-8">
          <section aria-labelledby="culture-title" className="rounded-[22px] bg-heritage px-4 py-5 text-white shadow-[0_10px_28px_rgba(27,67,50,0.12)] sm:px-6 sm:py-7">
            <p className="mb-1 text-[10px] font-bold uppercase tracking-[0.08em] text-[#f09a77]">Sylhet pilot · Living heritage</p>
            <h1 id="culture-title" className="font-serif text-[22px] font-bold leading-tight tracking-[-0.025em] sm:text-3xl">Culture Vault</h1>
            <p className="mt-1.5 max-w-2xl text-xs leading-5 text-[#e8f2ec] sm:text-sm">Document living traditions, community practices, music, festivals, and cultural knowledge with dignity, evidence, and custodial consent.</p>
            <form role="search" className="relative mt-4" onSubmit={(event) => event.preventDefault()}>
              <Icon name="search" className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#eff6f1]" />
              <label htmlFor="culture-search" className="sr-only">Search Culture Vault</label>
              <input id="culture-search" type="search" value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search traditions, festivals, and communities..." className="h-12 w-full rounded-xl border border-white/15 bg-white/12 pl-10 pr-10 text-xs text-white placeholder:text-[#e8eee9] transition-colors hover:bg-white/16 focus:bg-white/18 focus:outline-none" />
              {query ? <button type="button" onClick={() => setQuery("")} aria-label="Clear culture search" className="absolute right-1.5 top-1/2 grid h-9 w-9 -translate-y-1/2 place-items-center rounded-lg text-white transition-colors hover:bg-white/10"><Icon name="x" className="h-4 w-4" /></button> : null}
            </form>
          </section>

          <section aria-labelledby="classification-title" className="min-w-0 space-y-2">
            <div className="flex items-center justify-between gap-3 px-1"><h2 id="classification-title" className="font-mono text-[10px] font-semibold uppercase tracking-[0.12em] text-[#59615c]">Classifications</h2><span className="font-mono text-[9px] font-semibold text-terracotta">5 disciplines</span></div>
            <div className="hide-scrollbar -mx-3 flex gap-2 overflow-x-auto px-3 pb-1 sm:-mx-5 sm:px-5 lg:mx-0 lg:px-0">
              {classifications.map((filter) => <button key={filter} type="button" onClick={() => setClassification(filter)} aria-pressed={classification === filter} className={`min-h-11 shrink-0 rounded-full px-4 text-[11px] font-semibold transition-colors ${classification === filter ? "bg-heritage text-white" : "border border-[#e1e5e2] bg-white text-[#5e6761] hover:bg-[#f4f6f4]"}`}>{filter}</button>)}
            </div>
            <div className="hide-scrollbar -mx-3 flex gap-2 overflow-x-auto px-3 pb-1 sm:-mx-5 sm:px-5 lg:mx-0 lg:px-0">
              {areas.map((filter) => <button key={filter} type="button" onClick={() => setArea(filter)} aria-pressed={area === filter} className={`min-h-11 shrink-0 rounded-lg px-4 font-mono text-[10px] font-semibold transition-colors ${area === filter ? "border border-[#c9d9ff] bg-[#eef4ff] text-[#263d67]" : "border border-[#e1e5e2] bg-white text-[#68716b] hover:bg-[#f4f6f4]"}`}>{filter}</button>)}
            </div>
          </section>

          {filteredRecords.length ? (
            <section aria-label="Culture records" className="grid gap-5 md:grid-cols-2">
              {filteredRecords.map((record) => {
                const saved = bookmarks.includes(record.id);
                return (
                  <article key={record.id} className="flex min-w-0 flex-col overflow-hidden rounded-[18px] border border-[#e0e5e1] bg-white shadow-[0_4px_18px_rgba(27,67,50,0.05)]">
                    <div className="relative h-60 overflow-hidden bg-[#1a241f] sm:h-72">
                      <Image src={record.image.src} alt={record.image.alt} fill sizes="(max-width: 767px) 100vw, 50vw" className="object-cover" />
                      <div className="absolute inset-0 bg-gradient-to-t from-black/70 via-transparent to-black/10" />
                      <span className="absolute left-3 top-3 rounded-md bg-heritage/95 px-2.5 py-1 font-mono text-[9px] font-semibold text-[#d9f5e5]">{record.category}</span>
                      <span className="absolute right-3 top-3 rounded-md bg-[#fff0e9]/95 px-2.5 py-1 font-mono text-[9px] font-semibold text-[#8c321c]">{statusLabel(record.verificationStatus)}</span>
                      <span className="absolute bottom-3 left-3 flex items-center gap-1.5 text-[10px] font-semibold text-white"><Icon name="location" className="h-4 w-4 text-[#ff8a66]" />{record.location}</span>
                    </div>
                    <div className="flex flex-1 flex-col p-4">
                      <div className="flex items-start justify-between gap-3">
                        <div className="min-w-0"><h2 className="font-serif text-xl font-bold leading-6 text-[#1b2430]">{record.title}</h2><p className="font-bangla mt-1 text-sm font-semibold text-terracotta">{record.titleBangla}</p></div>
                        <button type="button" onClick={() => toggleBookmark(record)} aria-label={`${saved ? "Remove" : "Save"} ${record.title}`} aria-pressed={saved} className={`grid h-11 w-11 shrink-0 place-items-center rounded-xl border ${saved ? "border-heritage bg-heritage text-white" : "border-[#dfe4e0] bg-[#f8faf8] text-[#29342d]"}`}><Icon name="bookmark" className={`h-5 w-5 ${saved ? "fill-current" : ""}`} /></button>
                      </div>
                      <p className="mt-3 flex-1 text-xs leading-5 text-[#59635d] sm:text-[13px]">{record.description}</p>
                      <div className="mt-4 grid grid-cols-2 gap-2 rounded-xl bg-[#f1f5ff] p-3 text-[10px]"><span><span className="block font-mono text-[8px] uppercase tracking-[0.08em] text-[#78817b]">Region</span><span className="mt-1 block font-semibold text-[#354039]">{record.area}</span></span><span><span className="block font-mono text-[8px] uppercase tracking-[0.08em] text-[#78817b]">Documentation</span><span className="mt-1 block font-semibold text-[#a23e18]">{statusLabel(record.verificationStatus)}</span></span></div>
                      {record.id === "sylheti-dhamail" ? (
                        <Link href="/culture/sylheti-dhamail" className="mt-3 flex min-h-12 items-center justify-center gap-2 rounded-xl bg-heritage px-4 text-xs font-bold text-white hover:bg-heritage-deep">{record.actionLabel}<Icon name="arrow-right" className="h-4 w-4" /></Link>
                      ) : (
                        <button type="button" onClick={() => notifyComingSoon(`${record.title} dossier`)} className="mt-3 flex min-h-12 items-center justify-center gap-2 rounded-xl border border-[#d8e1dc] bg-[#f7f9f8] px-4 text-xs font-bold text-[#26332c] hover:bg-[#edf2ef]">{record.actionLabel}<Icon name="book-open" className="h-4 w-4" /></button>
                      )}
                    </div>
                  </article>
                );
              })}
            </section>
          ) : (
            <section aria-live="polite" className="rounded-[22px] border border-dashed border-[#cfd6d1] bg-white px-5 py-10 text-center"><span className="mx-auto grid h-12 w-12 place-items-center rounded-full bg-heritage-soft text-heritage"><Icon name="community" className="h-5 w-5" /></span><h2 className="mt-3 font-serif text-lg font-bold">No culture records found</h2><p className="mx-auto mt-1 max-w-md text-xs leading-5 text-muted">Try Dhamail, Seng Kut Snem, or reset the current filters.</p><button type="button" onClick={resetFilters} className="mt-4 min-h-11 rounded-xl bg-heritage px-5 text-xs font-semibold text-white">Show all culture</button></section>
          )}

          <section className="rounded-[20px] border border-[#dbe5f7] bg-[#eef4ff] p-4 text-[#29394f]">
            <div className="flex items-start gap-3"><span className="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-[#ffe3dc] text-[#a23e18]"><Icon name="shield" className="h-5 w-5" /></span><div><h2 className="text-sm font-bold">Custodial ethics protocol</h2><p className="mt-1 text-xs leading-5">Community visibility does not automatically make cultural knowledge appropriate for unrestricted publication. Records must respect consent, sacred boundaries, localized oral memory, and community publication decisions.</p></div></div>
          </section>
        </main>

        <nav aria-label="Mobile primary" className="fixed inset-x-3 bottom-2 z-30 mx-auto flex max-w-[430px] items-stretch rounded-2xl border border-[#e2e6e3] bg-white/96 p-1.5 shadow-[0_12px_30px_rgba(22,35,28,0.14)] backdrop-blur-md md:hidden">
          {navItems.map((item) => item.href ? (
            <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium ${item.active ? "text-[#17221b]" : item.label === "Add" ? "text-terracotta" : "text-[#8b928e]"}`}><span className={`grid h-7 w-7 place-items-center rounded-full ${item.active ? "bg-heritage-soft" : item.label === "Add" ? "bg-[#fff0ec]" : ""}`}><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>{item.label}</Link>
          ) : (
            <button key={item.label} type="button" onClick={() => notifyComingSoon(item.label)} className="flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium text-[#8b928e]"><span className="grid h-7 w-7 place-items-center rounded-full"><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>{item.label}</button>
          ))}
        </nav>
      </div>

      <div aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-22 z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs font-semibold text-white shadow-xl transition-all duration-200 md:bottom-6 ${toast ? "translate-y-0 opacity-100" : "translate-y-3 opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
