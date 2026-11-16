"use client";

import { bilingualIncludes } from '@/lib/i18n/translate';
import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { Icon, type IconName } from "@/components/icon";
import { useSavedHeritage } from "@/lib/use-saved-heritage";
import {
  foodVaultRecords,
  locationScopes,
  type LocationScope,
} from "@/lib/heritage-data";

const navItems: { label: string; icon: IconName; href?: string }[] = [
  { label: "Explore", icon: "home", href: "/" },
  { label: "Places", icon: "building", href: "/places" },
  { label: "Map", icon: "map" },
  { label: "Add", icon: "plus", href: "/add" },
  { label: "Registry", icon: "archive", href: "/registry" },
];

type AreaFilter = "All" | LocationScope["area"];

export function FoodScreen() {
  const [query, setQuery] = useState("");
  const [area, setArea] = useState<AreaFilter>("All");
  const [toast, setToast] = useState("");
  const { bookmarks, toggleBookmark } = useSavedHeritage();

  const filteredRecords = useMemo(() => {
    const normalized = query.trim().toLocaleLowerCase();
    return foodVaultRecords.filter((record) => {
      const matchesArea = area === "All" || record.area === area;
      const matchesQuery =
        !normalized ||
        [record.title, record.category, record.location, record.description].some(
          (value) => bilingualIncludes(value, normalized),
        );
      return matchesArea && matchesQuery;
    });
  }, [area, query]);

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 2500);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const notifyComingSoon = (label: string) => {
    setToast(`${label} will be available in a later build step.`);
  };

  return (
    <LocalizedContent><div className="min-h-screen overflow-x-clip bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1180px] overflow-x-clip bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-17 items-center justify-between gap-3 px-3 py-2.5 sm:px-5 lg:px-8">
            <div className="flex min-w-0 items-center gap-2">
              <Link href="/" aria-label="Back to Explore" className="grid h-11 w-11 shrink-0 place-items-center rounded-xl text-[#344039] hover:bg-[#f2f4f3]">
                <Icon name="arrow-left" className="h-5 w-5" />
              </Link>
              <Link href="/" className="flex min-w-0 items-center gap-2.5 rounded-lg focus-visible:outline-3">
                <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={40} height={40} className="h-9 w-9 shrink-0 object-contain" priority />
                <span className="min-w-0">
                  <span className="block truncate text-[15px] font-bold leading-tight tracking-[-0.02em] sm:text-base">Digital Heritage Ecosystem</span>
                  <span className="font-bangla block truncate text-[11px] font-semibold leading-4 text-terracotta">বাংলাদেশের ঐতিহ্য · Food Vault</span>
                </span>
              </Link>
            </div>

            <nav aria-label="Primary" className="hidden items-center gap-1 md:flex">
              {navItems.map((item) => item.href ? (
                <Link key={item.label} href={item.href} className={`flex min-h-11 items-center rounded-lg px-3 text-sm font-semibold transition-colors ${item.label === "Add" ? "text-terracotta hover:bg-[#fff0ec]" : "text-[#626963] hover:bg-[#f3f5f4] hover:text-heritage"}`}>{item.label}</Link>
              ) : (
                <button key={item.label} type="button" onClick={() => notifyComingSoon(item.label)} className="min-h-11 rounded-lg px-3 text-sm font-semibold text-[#626963] hover:bg-[#f3f5f4] hover:text-heritage">{item.label}</button>
              ))}
            </nav>
          </div>
        </header>

        <main className="min-w-0 space-y-5 px-3 pb-28 pt-3 sm:px-5 md:pb-14 lg:px-8">
          <section className="overflow-hidden rounded-[22px] bg-[linear-gradient(135deg,#5f320f_0%,#9a5f19_52%,#c9872e_100%)] px-4 py-5 text-white shadow-[0_10px_28px_rgba(103,57,17,0.16)] sm:px-6 sm:py-7">
            <p className="text-[10px] font-bold uppercase tracking-[0.1em] text-[#ffe2a8]">Sylhet pilot · Candidate register</p>
            <h1 className="mt-1 font-serif text-[24px] font-bold leading-tight sm:text-3xl">Food Heritage Vault</h1>
            <p className="mt-2 max-w-2xl text-xs leading-5 text-[#fff5df] sm:text-sm">Document traditional foods and generational food businesses without promoting unverified history as fact.</p>
            <form role="search" className="relative mt-4 max-w-2xl" onSubmit={(event) => event.preventDefault()}>
              <Icon name="search" className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-white" />
              <label htmlFor="food-search" className="sr-only">Search Food Vault</label>
              <input id="food-search" type="search" value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search food heritage candidates..." className="h-12 w-full rounded-xl border border-white/20 bg-white/14 pl-10 pr-10 text-xs text-white placeholder:text-[#fff1d8] focus:bg-white/20 focus:outline-none" />
              {query ? <button type="button" onClick={() => setQuery("")} aria-label="Clear food search" className="absolute right-1.5 top-1/2 grid h-9 w-9 -translate-y-1/2 place-items-center rounded-lg hover:bg-white/10"><Icon name="x" className="h-4 w-4" /></button> : null}
            </form>
          </section>

          <section aria-labelledby="food-area-title" className="min-w-0 space-y-2">
            <div className="flex items-center justify-between gap-3 px-1">
              <h2 id="food-area-title" className="text-[11px] font-semibold text-[#59615c] sm:text-xs">Filter by Area</h2>
              <span className="rounded-full bg-[#fff3d7] px-2.5 py-1 text-[9px] font-semibold text-[#76530d]">Prototype candidates only</span>
            </div>
            <div className="hide-scrollbar -mx-3 flex gap-2 overflow-x-auto px-3 pb-1 sm:-mx-5 sm:px-5 lg:mx-0 lg:px-0">
              {(["All", ...locationScopes.map((scope) => scope.area)] as AreaFilter[]).map((filter) => (
                <button key={filter} type="button" onClick={() => setArea(filter)} aria-pressed={area === filter} className={`min-h-11 shrink-0 rounded-full px-4 text-[11px] font-semibold transition-colors ${area === filter ? "bg-[#6d4316] text-white" : "border border-[#e1e5e2] bg-white text-[#5e6761] hover:bg-[#f4f6f4]"}`}>{filter === "All" ? "All candidates" : filter}</button>
              ))}
            </div>
          </section>

          {filteredRecords.length ? (
            <section aria-label="Food heritage candidates" className="grid gap-4 md:grid-cols-2">
              {filteredRecords.map((record) => (
                <article key={record.id} className="flex min-w-0 flex-col overflow-hidden rounded-[22px] border border-[#e8ebe9] bg-white shadow-[0_4px_18px_rgba(27,67,50,0.05)]">
                  <div className="relative h-64 bg-[#211d18] sm:h-72">
                    <Image src={record.image.src} alt={record.image.alt} fill sizes="(max-width: 767px) 100vw, 50vw" className="object-contain" />
                    <span className="absolute left-3 top-3 max-w-[calc(100%-5rem)] rounded-lg bg-[#725b0a]/95 px-2.5 py-1 font-mono text-[9px] font-semibold text-[#fff1a9] shadow-sm">{record.category}</span>
                    <button type="button" aria-label={`${bookmarks.includes(record.id) ? "Remove" : "Save"} ${record.title}`} aria-pressed={bookmarks.includes(record.id)} onClick={() => {
                      const { saved, persisted } = toggleBookmark(record.id);
                      setToast(!saved ? `${record.title} removed from your prototype registry.` : persisted ? `${record.title} saved to your prototype registry.` : `${record.title} saved temporarily. Device storage is unavailable.`);
                    }} className={`absolute right-3 top-3 grid h-11 w-11 place-items-center rounded-xl shadow-sm ${bookmarks.includes(record.id) ? "bg-heritage text-white" : "bg-white/95 text-[#29342d]"}`}><Icon name="bookmark" className={`h-5 w-5 ${bookmarks.includes(record.id) ? "fill-current" : ""}`} /></button>
                  </div>
                  <div className="flex flex-1 flex-col p-4">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <h2 className="font-serif text-xl font-bold text-[#1b2430]">{record.title}</h2>
                      <span className="rounded-full bg-[#fff3d7] px-2.5 py-1 text-[10px] font-semibold text-[#76530d]">Under Review</span>
                    </div>
                    <p className="mt-2 flex items-center gap-1.5 text-[11px] font-medium text-[#68716b]"><Icon name="location" className="h-4 w-4 shrink-0 text-terracotta" />{record.location}</p>
                    <p className="mt-3 flex-1 text-xs leading-5 text-[#656e68] sm:text-[13px]">{record.description}</p>
                    <Link href={`/food/${record.id}`} className="mt-4 flex min-h-11 items-center justify-center gap-2 rounded-xl bg-[#6d4316] px-4 text-xs font-bold text-white hover:bg-[#56320f]"><Icon name="book-open" className="h-4 w-4" />Review Candidate</Link>
                  </div>
                </article>
              ))}
            </section>
          ) : (
            <section aria-live="polite" className="rounded-[22px] border border-dashed border-[#cfd6d1] bg-white px-5 py-10 text-center">
              <span className="mx-auto grid h-12 w-12 place-items-center rounded-full bg-[#fff3d7] text-[#76530d]"><Icon name="bowl" className="h-5 w-5" /></span>
              <h2 className="mt-3 font-serif text-lg font-bold">No food candidates found</h2>
              <p className="mx-auto mt-1 max-w-md text-xs leading-5 text-muted">Try Gopal, Sylhet, or reset the current area filter.</p>
              <button type="button" onClick={() => { setArea("All"); setQuery(""); }} className="mt-4 min-h-11 rounded-xl bg-[#6d4316] px-5 text-xs font-semibold text-white">Show all candidates</button>
            </section>
          )}

          <section className="rounded-[22px] border border-[#efd6c8] bg-[#fff7f2] p-4 text-[#67301f]">
            <div className="flex items-start gap-3"><span className="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-[#ffe3d7] text-[#9d321b]"><Icon name="shield" className="h-5 w-5" /></span><div><h2 className="text-sm font-bold">Candidate does not mean verified heritage</h2><p className="mt-1 text-xs leading-5">Real photographs improve documentation, but historical claims still require reliable sources, community review, and controlled publication.</p></div></div>
          </section>
        </main>

        <nav aria-label="Mobile primary" className="fixed inset-x-3 bottom-2 z-30 mx-auto flex max-w-[430px] items-stretch rounded-2xl border border-[#e2e6e3] bg-white/96 p-1.5 shadow-[0_12px_30px_rgba(22,35,28,0.14)] backdrop-blur-md md:hidden">
          {navItems.map((item) => item.href ? (
            <Link key={item.label} href={item.href} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium ${item.label === "Add" ? "text-terracotta" : "text-[#8b928e]"}`}><span className={`grid h-7 w-7 place-items-center rounded-full ${item.label === "Add" ? "bg-[#fff0ec]" : ""}`}><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>{item.label}</Link>
          ) : (
            <button key={item.label} type="button" onClick={() => notifyComingSoon(item.label)} className="flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium text-[#8b928e]"><span className="grid h-7 w-7 place-items-center rounded-full"><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>{item.label}</button>
          ))}
        </nav>
      </div>

      <div aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-22 z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs font-semibold text-white shadow-xl transition-all duration-200 md:bottom-6 ${toast ? "translate-y-0 opacity-100" : "translate-y-3 opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
