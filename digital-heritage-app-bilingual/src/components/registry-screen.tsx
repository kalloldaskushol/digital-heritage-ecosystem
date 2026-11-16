"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useMemo, useRef, useState } from "react";
import { Icon, type IconName } from "@/components/icon";
import { filterSavedHeritage, getSavedHeritageRecords, type SavedHeritageFilter } from "@/lib/saved-heritage";
import { useSavedHeritage } from "@/lib/use-saved-heritage";

const navItems: { label: string; icon: IconName; href?: string; active?: boolean }[] = [
  { label: "Explore", icon: "home", href: "/" },
  { label: "Places", icon: "building", href: "/places" },
  { label: "Map", icon: "map" },
  { label: "Add", icon: "plus", href: "/add" },
  { label: "Registry", icon: "archive", href: "/registry", active: true },
];

const filters: { value: SavedHeritageFilter; label: string; icon: IconName }[] = [
  { value: "all", label: "All", icon: "archive" },
  { value: "places", label: "Places", icon: "building" },
  { value: "food", label: "Food", icon: "bowl" },
  { value: "culture", label: "Culture", icon: "community" },
];

export function RegistryScreen() {
  const { bookmarks, ready, storageAvailable, removeBookmark } = useSavedHeritage();
  const [query, setQuery] = useState("");
  const [filter, setFilter] = useState<SavedHeritageFilter>("all");
  const [toast, setToast] = useState("");
  const searchRef = useRef<HTMLInputElement>(null);
  const filterRef = useRef<HTMLButtonElement>(null);
  const records = useMemo(() => getSavedHeritageRecords(bookmarks), [bookmarks]);
  const visibleRecords = useMemo(() => filterSavedHeritage(records, filter, query), [records, filter, query]);

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 3000);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const comingLater = (label: string) => setToast(`${label} will be available in a later build step.`);
  const resetFilters = () => { setQuery(""); setFilter("all"); searchRef.current?.focus(); };

  return (
    <LocalizedContent><div data-registry-screen className="min-h-screen bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1180px] bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-17 items-center justify-between gap-2 px-3 py-2.5 sm:px-5 lg:px-8">
            <div className="flex min-w-0 items-center gap-1.5">
              <Link href="/" aria-label="Back to Explore" className="grid h-11 w-11 shrink-0 place-items-center rounded-xl text-[#344039] hover:bg-[#f2f4f3]"><Icon name="arrow-left" className="h-5 w-5" /></Link>
              <Link href="/" className="flex min-w-0 items-center gap-2 rounded-lg">
                <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={40} height={40} className="h-9 w-9 shrink-0 object-contain" priority />
                <span className="min-w-0"><span className="block text-[13px] font-bold leading-[18px] text-heritage sm:text-[15px]">Digital Heritage Ecosystem</span><span lang="bn" className="font-bangla block text-[10px] font-semibold leading-4 text-terracotta">বাংলাদেশের ঐতিহ্য · Registry</span></span>
              </Link>
            </div>
            <nav aria-label="Primary" className="hidden shrink-0 items-center gap-1 md:flex">
              {navItems.map((item) => item.href ? (
                <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-11 items-center rounded-lg px-3 text-sm font-semibold ${item.active ? "bg-heritage-soft text-heritage" : item.label === "Add" ? "text-terracotta hover:bg-[#fff0ec]" : "text-[#626963] hover:bg-[#f3f5f4]"}`}>{item.label}</Link>
              ) : <button key={item.label} type="button" onClick={() => comingLater(item.label)} className="min-h-11 rounded-lg px-3 text-sm font-semibold text-[#626963] hover:bg-[#f3f5f4]"><span className="text-sm">{item.label}</span></button>)}
            </nav>
            <Link href="/profile" aria-label="Open profile" className="grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-[#0d2f23] text-white hover:bg-heritage focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="user" className="h-5 w-5" /></Link>
          </div>
          <div className="flex min-h-9 flex-wrap items-center justify-between gap-1 border-t border-[#f0f1f0] px-4 py-1.5 text-[10px] sm:px-6 lg:px-9">
            <span className="flex items-center gap-1.5 font-mono font-semibold uppercase tracking-[0.06em] text-terracotta"><Icon name="location" className="h-3.5 w-3.5" />Sylhet pilot</span>
            <span className="flex items-center gap-1.5 font-semibold text-[#536059]"><Icon name="bookmark" className="h-3.5 w-3.5" />{storageAvailable ? "Saved locally" : "Temporary collection"}</span>
          </div>
        </header>

        <main className="min-w-0 space-y-5 px-3 pb-[calc(7rem+env(safe-area-inset-bottom))] pt-3 sm:px-5 md:pb-14 lg:px-8">
          <section className="relative overflow-hidden rounded-[22px] border-t-[3px] border-terracotta bg-heritage p-4 text-white shadow-[0_10px_28px_rgba(27,67,50,0.14)] sm:p-6">
            <div aria-hidden="true" className="pointer-events-none absolute -bottom-10 -right-8 grid h-44 w-44 place-items-center rounded-full border border-white/10"><div className="grid h-32 w-32 place-items-center rounded-full border border-white/10"><Icon name="bookmark" className="h-20 w-20 text-white/10" /></div></div>
            <div className="relative">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <span className="inline-flex items-center gap-1.5 rounded-md bg-white/10 px-2 py-1 font-mono text-[9px] font-semibold uppercase tracking-[0.08em] text-[#c1ecd4]"><Icon name="bookmark" className="h-3 w-3" />Personal collection</span>
                <span className="font-mono text-[10px] text-[#c1ecd4]">{ready ? `${records.length} saved` : "Loading…"}</span>
              </div>
              <h1 className="mt-2 font-serif text-[24px] font-bold leading-tight sm:text-3xl">Saved Heritage</h1>
              <p className="mt-2 max-w-xl text-xs leading-5 text-[#e8f2ec] sm:text-sm">Keep the places, food, and traditions you want to revisit.</p>
              <p className="mt-1 text-[11px] leading-5 text-[#c1ecd4]">{storageAvailable ? "Saved on this device. No account required." : "Temporary bookmarks only. Device storage is unavailable."}</p>
              <form role="search" onSubmit={(event) => event.preventDefault()} className="relative mt-3 max-w-2xl">
                <label htmlFor="registry-search" className="sr-only">Search saved heritage</label>
                <Icon name="search" className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#59645e]" />
                <input ref={searchRef} id="registry-search" type="search" value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search saved heritage…" className="h-12 w-full rounded-xl border border-white/20 bg-white pl-10 pr-12 text-xs text-ink placeholder:text-[#6e756f] focus:ring-2 focus:ring-[#f09a77] focus:outline-none" />
                {query ? <button type="button" aria-label="Clear saved heritage search" onClick={() => { setQuery(""); searchRef.current?.focus(); }} className="absolute right-0.5 top-1/2 grid h-11 w-11 -translate-y-1/2 place-items-center rounded-lg text-[#59645e] hover:bg-[#edf1ee]"><Icon name="x" className="h-4 w-4" /></button> : null}
              </form>
            </div>
          </section>

          {!storageAvailable ? <p role="status" className="rounded-xl border border-[#efd6c8] bg-[#fff7f2] px-4 py-3 text-xs leading-5 text-[#67301f]">Device storage is unavailable. You can still browse and save temporarily, but bookmarks may be lost when this page is reloaded.</p> : null}

          <section aria-label="Saved heritage filters" className="min-w-0 space-y-2">
            <div className="hide-scrollbar flex gap-2 overflow-x-auto pb-1">
              {filters.map((item) => {
                const count = item.value === "all" ? records.length : records.filter((record) => record.kind === item.value).length;
                return <button ref={item.value === "all" ? filterRef : undefined} key={item.value} type="button" aria-label={`${item.label} saved heritage`} aria-pressed={filter === item.value} onClick={() => setFilter(item.value)} className={`flex min-h-11 shrink-0 items-center gap-2 rounded-full px-4 text-[11px] font-semibold ${filter === item.value ? "bg-heritage text-white" : "border border-[#e1e5e2] bg-white text-[#4f5953] hover:bg-[#f4f6f4]"}`}><span className="text-[11px]">{item.label}</span><span className="font-mono text-[10px]">({count})</span></button>;
              })}
            </div>
            <p aria-live="polite" aria-atomic="true" className="px-1 text-[11px] leading-5 text-[#59615c]">{ready ? <>{`${visibleRecords.length} saved record${visibleRecords.length === 1 ? "" : "s"}`} {query.trim() || filter !== "all" ? `shown · ${records.length} total` : "in your collection"}</> : "Loading saved heritage…"}</p>
          </section>

          {!ready ? <section aria-busy="true" className="rounded-[22px] border border-[#e0e5e1] bg-white p-8 text-center text-sm text-muted">Loading your collection…</section> : !records.length ? (
            <section className="rounded-[22px] border border-[#e0e5e1] bg-white px-5 py-10 text-center shadow-[0_4px_18px_rgba(27,67,50,0.05)]">
              <span className="mx-auto grid h-20 w-20 place-items-center rounded-full bg-heritage-soft text-heritage"><Icon name="bookmark" className="h-9 w-9" /></span>
              <h2 className="mt-5 font-serif text-xl font-bold text-heritage">Your saved heritage starts here</h2>
              <p className="mx-auto mt-2 max-w-sm text-xs leading-6 text-[#59615c]">Save records while exploring Places, Food, and Culture.</p>
              <Link href="/" className="mx-auto mt-5 inline-flex min-h-12 items-center justify-center gap-2 rounded-xl bg-heritage px-6 text-xs font-semibold text-white hover:bg-heritage-deep">Explore Heritage<Icon name="arrow-right" className="h-4 w-4" /></Link>
            </section>
          ) : visibleRecords.length ? (
            <section aria-label="Saved heritage records" className="grid gap-5 md:grid-cols-2 lg:grid-cols-3">
              {visibleRecords.map((record) => {
                const category = filters.find((item) => item.value === record.kind)!;
                return (
                  <article key={record.id} className="flex min-w-0 flex-col overflow-hidden rounded-[20px] border border-[#e0e5e1] bg-white shadow-[0_4px_18px_rgba(27,67,50,0.05)]">
                    <div className={`relative h-60 overflow-hidden sm:h-64 ${record.imageFit === "contain" ? "bg-[#211d18]" : "bg-[#e7ede8]"}`}>
                      <Image src={record.image.src} alt={record.image.alt} fill sizes="(max-width: 767px) calc(100vw - 24px), (max-width: 1023px) 50vw, 370px" className={record.imageFit === "contain" ? "object-contain" : "object-cover"} />
                      <span className="absolute left-3 top-3 flex max-w-[calc(100%-5rem)] items-start gap-1.5 rounded-md bg-[#0b3222]/95 px-2.5 py-1.5 font-mono text-[9px] leading-4 font-semibold text-white"><Icon name={category.icon} className="mt-0.5 h-3.5 w-3.5 shrink-0 text-[#ffb59c]" /><span>{category.label} · {record.category}</span></span>
                      <button type="button" aria-label={`Remove ${record.title} from saved heritage`} onClick={() => { removeBookmark(record.id); setToast(`Removed ${record.title} from Saved Heritage.`); filterRef.current?.focus(); }} className="absolute right-3 top-3 grid h-11 w-11 place-items-center rounded-xl border border-white/40 bg-white/95 text-terracotta shadow-sm hover:bg-white"><Icon name="bookmark" className="h-5 w-5 fill-current" /></button>
                    </div>
                    <div className="flex flex-1 flex-col p-4">
                      <h2 className="font-serif text-xl font-bold leading-7 text-[#1b2430]">{record.title}</h2>
                      {record.titleBangla ? <p lang="bn" className="font-bangla mt-1 text-sm font-semibold text-terracotta">{record.titleBangla}</p> : null}
                      <p className="mt-2 flex items-start gap-1.5 text-[11px] leading-5 text-[#59615c]"><Icon name="location" className="mt-0.5 h-4 w-4 shrink-0 text-terracotta" /><span>{record.location}</span></p>
                      <p className="mt-3 flex-1 text-xs leading-6 text-[#59615c]">{record.description}</p>
                      {record.href ? <Link href={record.href} className="mt-4 flex min-h-12 items-center justify-center gap-2 rounded-xl border border-[#e0e4e1] bg-[#fafbfa] px-4 text-xs font-bold text-heritage hover:bg-heritage-soft">Open Record<Icon name="arrow-right" className="h-4 w-4" /></Link> : <button type="button" onClick={() => comingLater(`${record.title} dossier`)} className="mt-4 flex min-h-12 items-center justify-center gap-2 rounded-xl border border-[#e0e4e1] bg-[#fafbfa] px-4 text-xs font-bold text-heritage hover:bg-heritage-soft">Review Candidate<Icon name="arrow-right" className="h-4 w-4" /></button>}
                    </div>
                  </article>
                );
              })}
            </section>
          ) : (
            <section className="rounded-[22px] border border-dashed border-[#cfd6d1] bg-white px-5 py-10 text-center">
              <span className="mx-auto grid h-14 w-14 place-items-center rounded-full bg-heritage-soft text-heritage"><Icon name="search" className="h-6 w-6" /></span>
              <h2 className="mt-4 font-serif text-xl font-bold">{query.trim() ? "No saved records match your search." : "No saved records in this category"}</h2>
              <p className="mx-auto mt-2 max-w-sm text-xs leading-6 text-[#59615c]">Try another search or show all records in your collection.</p>
              <button type="button" onClick={resetFilters} className="mt-5 min-h-12 rounded-xl bg-heritage px-6 text-xs font-semibold text-white hover:bg-heritage-deep">{query.trim() ? "Clear search" : "Show all saved"}</button>
            </section>
          )}

          <p className="px-1 text-center text-[11px] leading-5 text-[#59615c]">Your personal collection, not an official heritage register.</p>
        </main>

        <nav aria-label="Mobile primary" className="fixed inset-x-3 bottom-[max(0.5rem,env(safe-area-inset-bottom))] z-30 mx-auto flex max-w-[430px] items-stretch rounded-2xl border border-[#e2e6e3] bg-white/96 p-1.5 shadow-[0_12px_30px_rgba(22,35,28,0.14)] backdrop-blur-md md:hidden">
          {navItems.map((item) => item.href ? (
            <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium ${item.active ? "bg-heritage-soft text-heritage" : item.label === "Add" ? "text-terracotta" : "text-[#626963]"}`}><span className={`grid h-7 w-7 place-items-center rounded-full ${item.label === "Add" ? "bg-[#fff0ec]" : ""}`}><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>{item.label}</Link>
          ) : <button key={item.label} type="button" onClick={() => comingLater(item.label)} className="flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium text-[#626963]"><span className="grid h-7 w-7 place-items-center rounded-full"><Icon name={item.icon} className="h-[18px] w-[18px]" /></span><span className="text-[9px]">{item.label}</span></button>)}
        </nav>
      </div>
      <div role="status" aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-[calc(6rem+env(safe-area-inset-bottom))] z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs leading-5 font-semibold text-white shadow-xl transition-opacity md:bottom-6 ${toast ? "opacity-100" : "opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
