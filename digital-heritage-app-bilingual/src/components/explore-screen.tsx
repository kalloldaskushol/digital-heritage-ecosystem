"use client";

import { bilingualIncludes } from '@/lib/i18n/translate';
import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { Icon, type IconName } from "@/components/icon";
import { LocationScopeSheet } from "@/components/location-scope-sheet";
import {
  heritagePillars,
  highlightRecords,
  locationScopes,
  nearbyRecords,
  type HighlightRecord,
  type LocationScope,
  type NearbyRecord,
} from "@/lib/heritage-data";

const toneClasses = {
  green: "bg-[#e8f7ef] text-[#0b8a4b]",
  terracotta: "bg-[#fff0ec] text-[#e85b3c]",
  blue: "bg-[#eef4ff] text-[#2f6fd3]",
};

const badgeClasses = {
  green: "bg-[#174f38] text-[#d9f5e5]",
  ochre: "bg-[#725b0a] text-[#fff1a9]",
  terracotta: "bg-[#793522] text-[#ffd7c9]",
};

const navItems: { label: string; icon: IconName; active?: boolean; href?: string }[] = [
  { label: "Explore", icon: "home", active: true, href: "/" },
  { label: "Places", icon: "building", href: "/places" },
  { label: "Map", icon: "map" },
  { label: "Add", icon: "plus", href: "/add" },
  { label: "Registry", icon: "archive", href: "/registry" },
];

function matchesQuery(
  item: HighlightRecord | NearbyRecord,
  normalizedQuery: string,
) {
  return Object.values(item).some(
    (value) =>
      typeof value === "string" &&
      bilingualIncludes(value, normalizedQuery),
  );
}

export function ExploreScreen() {
  const [query, setQuery] = useState("");
  const [selectedScope, setSelectedScope] = useState<LocationScope>(
    locationScopes[0],
  );
  const [isLocationOpen, setIsLocationOpen] = useState(false);
  const [toast, setToast] = useState("");

  const normalizedQuery = query.trim().toLocaleLowerCase();
  const filteredNearby = useMemo(
    () =>
      normalizedQuery
        ? nearbyRecords.filter((item) => matchesQuery(item, normalizedQuery))
        : nearbyRecords,
    [normalizedQuery],
  );
  const filteredHighlights = useMemo(
    () =>
      normalizedQuery
        ? highlightRecords.filter((item) =>
            matchesQuery(item, normalizedQuery),
          )
        : highlightRecords,
    [normalizedQuery],
  );

  const hasResults = filteredNearby.length + filteredHighlights.length > 0;

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 2600);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const notifyComingSoon = (label: string) => {
    setToast(`${label} will be available in a later build step.`);
  };

  return (
    <LocalizedContent><div className="min-h-screen overflow-x-clip bg-[#f2f4f8]">
      <div className="mx-auto min-h-screen w-full min-w-0 max-w-[1180px] overflow-x-clip bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-30 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="mx-auto flex min-h-17 items-center justify-between gap-3 px-3 py-2.5 sm:px-5 lg:px-8">
            <div className="flex min-w-0 items-center gap-2.5">
              <Image
                src="/images/heritage-logo.png"
                alt="Digital Heritage Ecosystem emblem"
                width={40}
                height={40}
                className="h-9 w-9 shrink-0 object-contain"
                priority
              />
              <div className="min-w-0">
                <p className="truncate text-[15px] font-bold leading-tight tracking-[-0.02em] text-[#182119] sm:text-base">
                  Digital Heritage Ecosystem
                </p>
                <p className="font-bangla truncate text-[11px] font-semibold leading-4 text-terracotta">
                  বাংলাদেশের ঐতিহ্য · Explore
                </p>
              </div>
            </div>

            <nav aria-label="Primary" className="hidden items-center gap-1 md:flex">
              {navItems.map((item) =>
                item.href ? (
                  <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-11 items-center rounded-lg px-3 text-sm font-semibold transition-colors ${item.active ? "bg-heritage-soft text-heritage" : item.label === "Add" ? "text-terracotta hover:bg-[#fff0ec]" : "text-[#626963] hover:bg-[#f3f5f4] hover:text-heritage"}`}>{item.label}</Link>
                ) : (
                  <button key={item.label} type="button" onClick={() => notifyComingSoon(item.label)} className={`min-h-11 rounded-lg px-3 text-sm font-semibold transition-colors ${item.label === "Add" ? "text-terracotta hover:bg-[#fff0ec]" : "text-[#626963] hover:bg-[#f3f5f4] hover:text-heritage"}`}>{item.label}</button>
                ),
              )}
            </nav>

            <div className="flex shrink-0 items-center gap-1.5">
              <button
                type="button"
                onClick={() => document.getElementById("heritage-search")?.focus()}
                aria-label="Focus heritage search"
                className="grid h-11 w-11 place-items-center rounded-xl bg-[#f3f5f8] text-[#344039] transition-colors hover:bg-[#e7ebe8]"
              >
                <Icon name="search" className="h-5 w-5" />
              </button>
              <Link
                href="/profile"
                aria-label="Open profile"
                className="grid h-11 w-11 place-items-center rounded-xl bg-[#0d2f23] text-white transition-colors hover:bg-heritage focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"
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
              className="flex min-h-9 min-w-0 items-center gap-1.5 rounded-lg px-1.5 text-left text-[11px] font-semibold text-[#3c4740] transition-colors hover:bg-[#f4f6f4]"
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
        </header>

        <main className="min-w-0 space-y-6 px-3 pb-28 pt-3 sm:px-5 md:space-y-8 md:pb-14 lg:px-8">
          <div className="grid min-w-0 grid-cols-[minmax(0,1fr)] gap-4 lg:grid-cols-[minmax(0,1.45fr)_minmax(280px,0.55fr)] lg:items-stretch">
            <section
              aria-labelledby="welcome-title"
              className="rounded-[22px] bg-heritage px-4 py-5 text-white shadow-[0_10px_28px_rgba(27,67,50,0.12)] sm:px-6 sm:py-7"
            >
              <p className="mb-1 text-[10px] font-bold uppercase tracking-[0.08em] text-[#f09a77]">
                Sylhet Heritage Hub
              </p>
              <h1
                id="welcome-title"
                className="font-serif text-[22px] font-bold leading-tight tracking-[-0.025em] sm:text-3xl"
              >
                Living Tapestry of Sylhet
              </h1>
              <p className="mt-1.5 max-w-2xl text-xs leading-5 text-[#e8f2ec] sm:text-sm">
                Explore protected monoliths, culinary heritage, and living traditions across the Surma Valley.
              </p>

              <form role="search" className="relative mt-4" onSubmit={(event) => event.preventDefault()}>
                <Icon name="search" className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#eff6f1]" />
                <label htmlFor="heritage-search" className="sr-only">Search pilot heritage records</label>
                <input
                  id="heritage-search"
                  type="search"
                  value={query}
                  onChange={(event) => setQuery(event.target.value)}
                  placeholder="Search relics, recipes, living arts..."
                  className="h-12 w-full rounded-xl border border-white/15 bg-white/12 pl-10 pr-10 text-xs text-white placeholder:text-[#e8eee9] transition-colors hover:bg-white/16 focus:bg-white/18 focus:outline-none"
                />
                {query ? (
                  <button type="button" aria-label="Clear search" onClick={() => setQuery("")} className="absolute right-1.5 top-1/2 grid h-9 w-9 -translate-y-1/2 place-items-center rounded-lg text-white transition-colors hover:bg-white/10">
                    <Icon name="x" className="h-4 w-4" />
                  </button>
                ) : null}
              </form>
            </section>

            <section aria-labelledby="scope-title" className="flex min-h-22 flex-wrap items-center justify-between gap-3 rounded-2xl border border-[#eceeed] bg-white px-4 py-3 shadow-[0_3px_12px_rgba(27,67,50,0.04)] lg:flex-col lg:items-start lg:justify-center lg:px-6">
              <div className="flex min-w-0 flex-1 basis-36 items-center gap-3 lg:flex-none lg:basis-auto">
                <span className="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-[#fff2ed] text-terracotta"><Icon name="compass" className="h-5 w-5" /></span>
                <div className="min-w-0">
                  <p id="scope-title" className="text-[9px] font-semibold uppercase tracking-[0.08em] text-[#8a918d]">Survey scope</p>
                  <p className="text-xs font-bold text-[#25302a] [overflow-wrap:anywhere] sm:text-sm">Sylhet &gt; {selectedScope.area}</p>
                </div>
              </div>
              <button type="button" onClick={() => setIsLocationOpen(true)} className="flex min-h-11 shrink-0 items-center gap-1 rounded-xl border border-[#e6e9e7] px-3 text-[11px] font-semibold text-[#3b4540] transition-colors hover:border-[#cfd6d1] hover:bg-[#f7f8f7]">
                Switch <Icon name="chevron-down" className="h-3.5 w-3.5" />
              </button>
            </section>
          </div>

          <section aria-labelledby="pillars-title">
            <div className="mb-3 flex items-end justify-between gap-3">
              <h2 id="pillars-title" className="text-sm font-bold sm:text-base">Pillars</h2>
              <p className="text-[10px] font-medium text-[#9aa09c]">Demo counts</p>
            </div>
            <div className="grid grid-cols-3 gap-2.5 sm:gap-4">
              {heritagePillars.map((pillar) => {
                const className = "group min-w-0 min-h-25 rounded-2xl border border-[#eceeed] bg-white px-2 py-3 text-center [overflow-wrap:anywhere] shadow-[0_3px_12px_rgba(27,67,50,0.04)] transition-all hover:-translate-y-0.5 hover:border-[#d8ddd9] hover:shadow-md sm:min-h-30 sm:px-4";
                const content = <><span className={`mx-auto grid h-10 w-10 place-items-center rounded-xl ${toneClasses[pillar.tone]}`}><Icon name={pillar.icon} className="h-5 w-5" /></span><span className="mt-2 block text-xs font-semibold text-[#25302a] sm:text-sm">{pillar.label}</span><span className="mt-1 block text-[9px] font-semibold text-terracotta sm:text-[10px]">{pillar.count} {pillar.countLabel}</span></>;
                const href =
                  pillar.id === "places"
                    ? "/places"
                    : pillar.id === "food"
                      ? "/food"
                      : "/culture";
                return href ? (
                  <Link key={pillar.id} href={href} className={className}>{content}</Link>
                ) : (
                  <button key={pillar.id} type="button" onClick={() => notifyComingSoon(pillar.label)} className={className}>
                    {content}
                  </button>
                );
              })}
            </div>
          </section>

          {hasResults ? (
            <>
              {filteredNearby.length ? (
                <section aria-labelledby="nearby-title" className="min-w-0">
                  <div className="mb-3 flex items-center justify-between gap-3">
                    <h2 id="nearby-title" className="text-sm font-bold sm:text-base">Nearby</h2>
                    <span className="rounded-full bg-[#dff8e9] px-2.5 py-1 text-[9px] font-semibold text-[#168249]">Demo distances</span>
                  </div>
                  <div className="hide-scrollbar -mx-3 flex snap-x gap-2.5 overflow-x-auto px-3 pb-1 sm:-mx-5 sm:px-5 lg:mx-0 lg:grid lg:grid-cols-2 lg:overflow-visible lg:px-0">
                    {filteredNearby.map((item) => (
                      <button key={item.id} type="button" onClick={() => notifyComingSoon(item.title)} className="w-[72vw] min-w-[205px] max-w-[290px] snap-start rounded-2xl border border-[#eceeed] bg-white p-3.5 text-left shadow-[0_3px_12px_rgba(27,67,50,0.04)] transition-all hover:-translate-y-0.5 hover:border-[#d8ddd9] lg:w-auto lg:max-w-none">
                        <span className="flex items-center justify-between gap-3">
                          <span className={`rounded-full px-2 py-1 text-[9px] font-semibold ${toneClasses[item.tone]}`}>{item.distance}</span>
                          <span className="text-[9px] text-[#959c98]">{item.type}</span>
                        </span>
                        <span className="mt-2.5 block truncate text-xs font-bold text-[#222c26]">{item.title}</span>
                        <span className="mt-1 block truncate text-[10px] text-[#7a817d]">{item.location}</span>
                      </button>
                    ))}
                  </div>
                </section>
              ) : null}

              {filteredHighlights.length ? (
                <section aria-labelledby="highlights-title">
                  <div className="mb-3 flex items-center justify-between gap-3">
                    <h2 id="highlights-title" className="text-sm font-bold sm:text-base">Highlights</h2>
                    <button type="button" onClick={() => notifyComingSoon("All highlights")} className="flex min-h-11 items-center gap-0.5 px-1 text-[10px] font-semibold text-terracotta hover:text-[#bf3d25]">View All <Icon name="chevron-right" className="h-3.5 w-3.5" /></button>
                  </div>
                  <div className="grid gap-4 md:grid-cols-2">
                    {filteredHighlights.map((item) => (
                      <article key={item.id} className="overflow-hidden rounded-[22px] border border-[#e8ebe9] bg-white shadow-[0_4px_18px_rgba(27,67,50,0.05)]">
                        <div className="relative h-56 bg-[#211d18] sm:h-64 lg:h-72">
                          {item.media.kind === "image" ? (
                            <Image
                              src={item.media.image.src}
                              alt={item.media.image.alt}
                              fill
                              sizes="(max-width: 767px) 100vw, 50vw"
                              className={item.media.fit === "contain" ? "object-contain" : "object-cover"}
                            />
                          ) : (
                            <div
                              role="img"
                              aria-label={`${item.media.label} for ${item.title}`}
                              className="absolute inset-0 flex flex-col items-center justify-center overflow-hidden bg-[radial-gradient(circle_at_25%_20%,rgba(255,255,255,0.28),transparent_34%),linear-gradient(135deg,#c18b2d_0%,#8a5c12_100%)] text-[#fff7df]"
                            >
                              <span className="absolute -right-10 -top-12 h-36 w-36 rounded-full border border-white/15" />
                              <span className="absolute -bottom-14 -left-8 h-40 w-40 rounded-full border border-white/10" />
                              <span className="grid h-14 w-14 place-items-center rounded-2xl border border-white/25 bg-white/12 shadow-lg backdrop-blur-sm">
                                <Icon name={item.media.icon} className="h-7 w-7" />
                              </span>
                              <span className="mt-2 rounded-full bg-black/20 px-3 py-1 text-[10px] font-semibold tracking-wide">
                                {item.media.label}
                              </span>
                            </div>
                          )}
                          <div className="absolute inset-0 bg-gradient-to-t from-black/85 via-black/12 to-transparent" />
                          <div className="absolute inset-x-4 bottom-3.5 text-white">
                            <span className={`inline-flex rounded-md px-2 py-1 font-mono text-[9px] font-semibold uppercase tracking-[0.03em] ${badgeClasses[item.tone]}`}>{item.category}</span>
                            <h3 className="mt-1 font-serif text-base font-bold leading-5 sm:text-lg">{item.title}</h3>
                          </div>
                        </div>
                        <div className="p-3.5">
                          {item.location || item.verificationStatus ? (
                            <div className="mb-2 flex flex-wrap items-center gap-1.5 text-[10px] font-semibold">
                              {item.location ? (
                                <span className="text-[#6d746f]">{item.location}</span>
                              ) : null}
                              {item.location && item.verificationStatus ? (
                                <span aria-hidden="true" className="text-[#b0b5b1]">•</span>
                              ) : null}
                              {item.verificationStatus ? (
                                <span className="rounded-full bg-[#fff3d7] px-2 py-1 text-[#76530d]">
                                  Under Review
                                </span>
                              ) : null}
                            </div>
                          ) : null}
                          <p className="line-clamp-3 min-h-15 text-[11px] leading-5 text-[#6d746f] sm:text-xs">{item.description}</p>
                          {item.id === "gopal-mishty-ghor-sylhet" || item.id === "sylheti-dhamail" ? (
                            <Link href={item.id === "sylheti-dhamail" ? "/culture/sylheti-dhamail" : "/food/gopal-mishty-ghor-sylhet"} className="mt-3 flex min-h-11 w-full items-center justify-center rounded-lg border border-[#e3e7e4] bg-[#fbfcfb] px-4 text-[11px] font-semibold text-[#28332c] transition-colors hover:border-[#cbd4cd] hover:bg-[#f2f5f3]">{item.actionLabel}</Link>
                          ) : (
                            <button type="button" onClick={() => notifyComingSoon(item.title)} className="mt-3 min-h-11 w-full rounded-lg border border-[#e3e7e4] bg-[#fbfcfb] px-4 text-[11px] font-semibold text-[#28332c] transition-colors hover:border-[#cbd4cd] hover:bg-[#f2f5f3]">{item.actionLabel}</button>
                          )}
                        </div>
                      </article>
                    ))}
                  </div>
                </section>
              ) : null}
            </>
          ) : (
            <section aria-live="polite" className="rounded-[22px] border border-dashed border-[#cfd6d1] bg-white px-5 py-10 text-center">
              <span className="mx-auto grid h-12 w-12 place-items-center rounded-full bg-heritage-soft text-heritage"><Icon name="search" className="h-5 w-5" /></span>
              <h2 className="mt-3 font-serif text-lg font-bold">No pilot records found</h2>
              <p className="mx-auto mt-1 max-w-sm text-xs leading-5 text-muted">Try another name, place, food, or cultural practice from the current demo collection.</p>
              <button type="button" onClick={() => setQuery("")} className="mt-4 min-h-11 rounded-xl bg-heritage px-5 text-xs font-semibold text-white hover:bg-heritage-deep">Clear search</button>
            </section>
          )}

          {!normalizedQuery ? (
            <div className="grid gap-4 lg:grid-cols-[1.2fr_0.8fr]">
              <section aria-labelledby="topography-title">
                <div className="mb-3 flex items-center justify-between gap-3">
                  <h2 id="topography-title" className="text-sm font-bold sm:text-base">Territorial Topography</h2>
                  <span className="text-[9px] font-semibold text-terracotta">Jaintiapur Pilot Grid</span>
                </div>
                <div className="map-grid relative min-h-40 overflow-hidden rounded-[22px] border border-[#e6e9e7]">
                  <svg aria-hidden="true" viewBox="0 0 700 260" className="absolute inset-0 h-full w-full opacity-70">
                    <path d="M30 203C112 156 158 194 232 145c69-46 116-18 174-57 74-50 140-9 259-52" fill="none" stroke="#c7d4cb" strokeWidth="3" strokeDasharray="7 9" />
                    <circle cx="232" cy="145" r="8" fill="#eb5737" />
                    <circle cx="406" cy="88" r="6" fill="#1b4332" />
                  </svg>
                  <div className="absolute inset-x-3 bottom-3 flex flex-wrap items-center justify-between gap-2 rounded-xl border border-[#e6e9e7] bg-white/92 p-2 shadow-sm backdrop-blur">
                    <span className="flex items-center gap-1.5 font-mono text-[9px] font-medium text-[#4a534d] sm:text-[10px]"><Icon name="location" className="h-4 w-4 shrink-0 text-terracotta" />Demo grid: 25.1322° N, 92.1198° E</span>
                    <button type="button" onClick={() => notifyComingSoon("Heritage Atlas")} className="min-h-11 rounded-lg bg-[#17201c] px-4 text-[10px] font-semibold text-white hover:bg-black">Explore Atlas</button>
                  </div>
                </div>
              </section>

              <section aria-labelledby="contribute-title" className="flex flex-col justify-between rounded-[22px] border border-[#e8ebe9] bg-white p-3.5 shadow-[0_4px_18px_rgba(27,67,50,0.05)] lg:mt-8">
                <div className="flex items-start gap-3">
                  <span className="grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-[#fff0eb] text-terracotta"><Icon name="target" className="h-5 w-5" /></span>
                  <div>
                    <h2 id="contribute-title" className="text-sm font-bold">Contribute an Asset</h2>
                    <p className="mt-0.5 text-[10px] leading-4 text-[#7c837e] sm:text-xs sm:leading-5">Submit uncataloged shrines, cultivars, or folklore for archival review.</p>
                  </div>
                </div>
                <Link href="/add" className="mt-3 flex min-h-12 w-full items-center justify-center gap-2 rounded-xl bg-terracotta px-4 text-xs font-bold text-white shadow-[0_8px_18px_rgba(235,87,55,0.2)] transition-colors hover:bg-[#d94729]">Submit Heritage Asset <Icon name="arrow-right" className="h-4 w-4" /></Link>
              </section>
            </div>
          ) : null}
        </main>

        <nav aria-label="Mobile primary" className="fixed inset-x-3 bottom-2 z-30 mx-auto flex max-w-[430px] items-stretch justify-around rounded-2xl border border-[#e2e6e3] bg-white/96 p-1.5 shadow-[0_12px_30px_rgba(22,35,28,0.14)] backdrop-blur-md md:hidden">
          {navItems.map((item) => item.href ? (
            <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium transition-colors ${item.active ? "text-[#17221b]" : item.label === "Add" ? "text-terracotta" : "text-[#8b928e] hover:bg-[#f4f6f4] hover:text-heritage"}`}><span className={`grid h-7 w-7 place-items-center rounded-full ${item.label === "Add" ? "bg-[#fff0ec]" : ""}`}><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>{item.label}</Link>
          ) : (
            <button key={item.label} type="button" onClick={() => notifyComingSoon(item.label)} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium transition-colors ${item.label === "Add" ? "text-terracotta" : "text-[#8b928e] hover:bg-[#f4f6f4] hover:text-heritage"}`}><span className={`grid h-7 w-7 place-items-center rounded-full ${item.label === "Add" ? "bg-[#fff0ec]" : ""}`}><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>{item.label}</button>
          ))}
        </nav>
      </div>

      {isLocationOpen ? (
        <LocationScopeSheet selectedScope={selectedScope} onClose={() => setIsLocationOpen(false)} onSelect={(scope) => { setSelectedScope(scope); setIsLocationOpen(false); setToast(`Survey scope changed to ${scope.area}.`); }} />
      ) : null}

      <div aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-22 z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs font-semibold text-white shadow-xl transition-all duration-200 lg:bottom-6 ${toast ? "translate-y-0 opacity-100" : "translate-y-3 opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
