"use client";

import { LocalizedContent, Literal } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState, type KeyboardEvent } from "react";
import { Icon, type IconName } from "@/components/icon";
import { contributionLocationLabel } from "@/lib/contribution-draft";
import { contributionPillars, type ContributionDraft } from "@/lib/heritage-data";
import { useContributionDraft } from "@/lib/use-contribution-draft";

const navItems: { label: string; icon: IconName; href?: string; active?: boolean }[] = [
  { label: "Explore", icon: "home", href: "/" },
  { label: "Places", icon: "building", href: "/places" },
  { label: "Map", icon: "map" },
  { label: "Add", icon: "plus", href: "/add", active: true },
  { label: "Registry", icon: "archive", href: "/registry" },
];

function DraftBadges({ draft }: { draft: ContributionDraft }) {
  const pillar = contributionPillars.find((item) => item.id === draft.pillar)!;
  return (
    <LocalizedContent><div className="flex items-center justify-between gap-3">
      <div className="flex items-center gap-2.5">
        <span className="grid h-11 w-11 place-items-center rounded-xl bg-[#f0f3f8] text-heritage"><Icon name={pillar.icon} className="h-6 w-6" /></span>
        <span className="rounded-full bg-[#c4ead5] px-3 py-1 font-mono text-[10px] font-semibold uppercase tracking-[0.08em] text-heritage">{pillar.label}</span>
      </div>
      <span className="rounded-full bg-[#ffdad0] px-3 py-1 font-mono text-[10px] font-semibold uppercase tracking-[0.08em] text-[#6e2b17]">Draft</span>
    </div></LocalizedContent>
  );
}

function DraftSummary({ draft, onClose }: { draft: ContributionDraft; onClose: () => void }) {
  const dialogRef = useRef<HTMLDialogElement>(null);
  const closeRef = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    const dialog = dialogRef.current!;
    const opener = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    const previousOverflow = document.body.style.overflow;
    dialog.showModal();
    document.body.style.overflow = "hidden";
    closeRef.current?.focus();
    return () => {
      dialog.close();
      document.body.style.overflow = previousOverflow;
      if (opener?.isConnected) opener.focus();
    };
  }, []);

  const keepFocusInSheet = (event: KeyboardEvent<HTMLDialogElement>) => {
    if (event.key !== "Tab") return;
    const controls = Array.from(dialogRef.current!.querySelectorAll<HTMLElement>('button:not(:disabled), a[href]'));
    const first = controls[0];
    const last = controls.at(-1);
    if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last?.focus(); }
    else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first?.focus(); }
  };

  return (
    <LocalizedContent><dialog ref={dialogRef} aria-modal="true" aria-labelledby="draft-summary-title" aria-describedby="draft-summary-note" onKeyDown={keepFocusInSheet} onCancel={(event) => { event.preventDefault(); onClose(); }} onClick={(event) => {
      if (event.target !== event.currentTarget) return;
      const rect = event.currentTarget.getBoundingClientRect();
      if (event.clientX < rect.left || event.clientX > rect.right || event.clientY < rect.top || event.clientY > rect.bottom) onClose();
    }} className="fixed inset-x-0 bottom-0 top-auto m-0 mx-auto max-h-[90dvh] w-full max-w-[560px] overflow-y-auto rounded-t-[26px] border-0 bg-parchment p-0 text-ink shadow-2xl backdrop:bg-[#11231b]/50 backdrop:backdrop-blur-sm">
      <div className="sticky top-0 z-10 flex items-center justify-between gap-3 border-b border-[#e2e7e3] bg-parchment px-5 py-3">
        <div><p className="font-mono text-[9px] uppercase tracking-widest text-terracotta">Saved locally</p><h2 id="draft-summary-title" className="mt-1 font-serif text-xl font-bold text-heritage">Draft Summary</h2></div>
        <button ref={closeRef} type="button" aria-label="Close draft summary" onClick={onClose} className="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-white text-[#4f5a53] hover:bg-[#e7ede8]"><Icon name="x" className="h-5 w-5" /></button>
      </div>
      <div className="space-y-4 px-5 py-5 [overflow-wrap:anywhere]">
        <DraftBadges draft={draft} />
        <h3 className="font-serif text-[22px] font-bold leading-8"><Literal fallback="Untitled draft">{draft.title.trim()}</Literal></h3>
        <dl className="space-y-4 text-xs leading-6">
          <div><dt className="font-semibold text-heritage">Location</dt><dd className="mt-0.5 text-[#59615c]">{contributionLocationLabel(draft.location)}</dd></div>
          <div><dt className="font-semibold text-heritage">Village, mauza, or local landmark</dt><dd className="mt-0.5 whitespace-pre-wrap text-[#59615c]"><Literal fallback="Not provided yet">{draft.landmark.trim()}</Literal></dd></div>
          <div><dt className="font-semibold text-heritage">Description & Cultural Lore</dt><dd className="mt-0.5 whitespace-pre-wrap text-[#59615c]"><Literal fallback="Not provided yet">{draft.description.trim()}</Literal></dd></div>
          <div><dt className="font-semibold text-heritage">Tradition Bearer</dt><dd className="mt-0.5 whitespace-pre-wrap text-[#59615c]"><Literal fallback={draft.hasTraditionBearer ? "Name not provided yet" : "Not included in this draft"}>{draft.hasTraditionBearer ? draft.traditionBearer.trim() : null}</Literal></dd></div>
        </dl>
        <p id="draft-summary-note" className="flex items-start gap-2 rounded-xl border border-[#eed9ce] bg-[#fff6ef] p-3 text-[11px] leading-5 text-[#67301f]"><Icon name="photo-add" className="mt-0.5 h-4 w-4 shrink-0" /><span>Photo and audio attachments are session-only and may need to be reattached.</span></p>
        <p className="text-[11px] leading-5 text-[#59615c]">This is an unverified local draft, not a submitted or published heritage record.</p>
      </div>
      <div className="sticky bottom-0 border-t border-[#e2e7e3] bg-parchment px-5 pt-3 pb-[max(1rem,env(safe-area-inset-bottom))]">
        <Link href="/add" className="flex min-h-12 items-center justify-center gap-2 rounded-xl bg-heritage px-4 text-xs font-semibold text-white hover:bg-heritage-deep focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="edit" className="h-4 w-4" />Continue Editing</Link>
      </div>
    </dialog></LocalizedContent>
  );
}

export function MySubmissionsScreen() {
  const { draft, ready, storageAvailable, invalid } = useContributionDraft();
  const [activeTab, setActiveTab] = useState<"drafts" | "submissions">("drafts");
  const [summaryDraft, setSummaryDraft] = useState<ContributionDraft | null>(null);
  const [toast, setToast] = useState("");
  const draftTabRef = useRef<HTMLButtonElement>(null);
  const submissionsTabRef = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 3000);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const comingLater = (label: string) => setToast(`${label} will be available in a later build step.`);
  const navigateTabs = (event: KeyboardEvent<HTMLButtonElement>) => {
    if (!["ArrowLeft", "ArrowRight", "Home", "End"].includes(event.key)) return;
    event.preventDefault();
    const next = event.key === "Home" ? "drafts" : event.key === "End" ? "submissions" : activeTab === "drafts" ? "submissions" : "drafts";
    setActiveTab(next);
    (next === "drafts" ? draftTabRef : submissionsTabRef).current?.focus();
  };

  return (
    <LocalizedContent><div data-submissions-screen className="min-h-screen bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1180px] bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-17 items-center justify-between gap-2 px-3 py-2.5 sm:px-5 lg:px-8">
            <div className="flex min-w-0 items-center gap-1.5">
              <Link href="/add" aria-label="Back to Add Heritage" className="grid h-11 w-11 shrink-0 place-items-center rounded-xl text-[#344039] hover:bg-[#f2f4f3]"><Icon name="arrow-left" className="h-5 w-5" /></Link>
              <Link href="/" className="flex min-w-0 items-center gap-2 rounded-lg">
                <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={40} height={40} className="h-9 w-9 shrink-0 object-contain" priority />
                <span className="min-w-0"><span className="block text-[13px] font-bold leading-[18px] text-heritage sm:text-[15px]">Digital Heritage Ecosystem</span><span className="block text-[10px] font-semibold leading-4 text-terracotta">My Submissions</span></span>
              </Link>
            </div>
            <nav aria-label="Primary" className="hidden shrink-0 items-center gap-1 md:flex">
              {navItems.map((item) => item.href ? <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-11 items-center rounded-lg px-3 text-sm font-semibold ${item.active ? "bg-[#fff0ec] text-terracotta" : "text-[#626963] hover:bg-[#f3f5f4]"}`}>{item.label}</Link> : <button key={item.label} type="button" onClick={() => comingLater(item.label)} className="min-h-11 rounded-lg px-3 text-[#626963] hover:bg-[#f3f5f4]"><span className="text-sm">{item.label}</span></button>)}
            </nav>
            <Link href="/profile" aria-label="Open profile" className="grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-[#0d2f23] text-white hover:bg-heritage focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="user" className="h-5 w-5" /></Link>
          </div>
          <div className="flex min-h-9 flex-wrap items-center justify-between gap-1 border-t border-[#f0f1f0] px-4 py-1.5 text-[10px] sm:px-6 lg:px-9">
            <span className="flex items-center gap-1.5 font-mono font-semibold uppercase tracking-[0.06em] text-terracotta"><Icon name="location" className="h-3.5 w-3.5" />Sylhet pilot</span>
            <span className="font-semibold text-[#536059]">Local prototype</span>
          </div>
        </header>

        <main className="mx-auto min-w-0 max-w-[980px] space-y-5 px-3 pb-[calc(7rem+env(safe-area-inset-bottom))] pt-3 sm:px-5 md:pb-14 lg:px-8">
          <section className="relative overflow-hidden rounded-[22px] border-t-[3px] border-terracotta bg-heritage p-5 text-white shadow-[0_10px_28px_rgba(27,67,50,0.14)] sm:p-6">
            <div aria-hidden="true" className="pointer-events-none absolute -bottom-12 -right-8 grid h-44 w-44 place-items-center rounded-full border border-white/10"><div className="grid h-32 w-32 place-items-center rounded-full border border-white/10"><Icon name="archive" className="h-20 w-20 text-white/10" /></div></div>
            <div className="relative">
              <span className="inline-flex rounded-md bg-white/10 px-2 py-1 font-mono text-[9px] font-semibold uppercase tracking-[0.08em] text-[#c1ecd4]">Contributor workspace</span>
              <h1 className="mt-2 font-serif text-[26px] font-bold leading-tight sm:text-3xl">My Submissions</h1>
              <p className="mt-2 max-w-xl text-xs leading-6 text-[#e8f2ec] sm:text-sm">Continue your heritage draft and follow your contributions.</p>
              <p className="mt-3 flex items-start gap-2 rounded-xl bg-[#103828]/65 p-3 text-[11px] leading-5 text-[#daf0e3] sm:text-xs"><Icon name="shield" className="mt-0.5 h-4 w-4 shrink-0" /><span>Pilot mode: drafts are saved on this device. Submission tracking is not connected yet.</span></p>
            </div>
          </section>

          {!storageAvailable ? <p role="status" className="rounded-xl border border-[#efd6c8] bg-[#fff7f2] px-4 py-3 text-xs leading-5 text-[#67301f]">Device storage is unavailable. Saved drafts cannot be read or restored here.</p> : invalid ? <p role="status" className="rounded-xl border border-[#efd6c8] bg-[#fff7f2] px-4 py-3 text-xs leading-5 text-[#67301f]">The saved draft could not be read. Existing data was left untouched. Open Add Heritage to prepare and manually save a replacement.</p> : null}

          <div className="space-y-2">
            <div role="tablist" aria-label="Contribution workspace" className="flex gap-2">
              {(["drafts", "submissions"] as const).map((tab) => <button key={tab} ref={tab === "drafts" ? draftTabRef : submissionsTabRef} id={`${tab}-tab`} type="button" role="tab" aria-selected={activeTab === tab} aria-controls={`${tab}-panel`} tabIndex={activeTab === tab ? 0 : -1} onKeyDown={navigateTabs} onClick={() => setActiveTab(tab)} className={`flex min-h-12 min-w-0 items-center justify-center gap-1.5 rounded-2xl px-4 font-semibold transition-colors sm:px-6 ${activeTab === tab ? "bg-heritage text-white shadow-sm" : "bg-white text-[#4f5953] hover:bg-[#ecf1ed]"}`}><span className="text-xs">{tab === "drafts" ? "Drafts" : "Submissions"}</span><span className="font-mono text-[11px]">({tab === "drafts" ? ready ? draft ? 1 : 0 : "…" : 0})</span></button>)}
            </div>
            <p aria-live="polite" aria-atomic="true" className="flex items-center gap-1.5 px-1 font-mono text-[10px] leading-5 text-[#59615c]"><span className="h-1.5 w-1.5 shrink-0 rounded-full bg-terracotta" />{activeTab === "submissions" ? "Submission tracking is not connected" : !ready ? "Loading your local draft…" : !storageAvailable ? "Device storage unavailable" : invalid ? "No readable local draft" : `${draft ? 1 : 0} local draft${draft ? "" : "s"} stored on this device`}</p>
          </div>

          <section id="drafts-panel" role="tabpanel" aria-labelledby="drafts-tab" hidden={activeTab !== "drafts"} tabIndex={0} className="rounded-[22px] focus-visible:outline-terracotta">
            {!ready ? <div aria-busy="true" className="rounded-[22px] border border-[#e0e5e1] bg-white p-8 text-center text-sm text-muted">Loading your draft…</div> : draft ? (
              <article className="min-w-0 rounded-[22px] border border-[#e6eae7] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.05)] sm:p-6">
                <DraftBadges draft={draft} />
                <h2 className="mt-4 font-serif text-[22px] font-bold leading-8 text-[#1b2430] [overflow-wrap:anywhere] sm:text-2xl"><Literal fallback="Untitled draft">{draft.title.trim()}</Literal></h2>
                <p className="mt-2 flex items-start gap-1.5 text-xs leading-6 text-[#59615c] [overflow-wrap:anywhere]"><Icon name="location" className="mt-1 h-4 w-4 shrink-0 text-terracotta" /><span>{contributionLocationLabel(draft.location)}{draft.landmark.trim() ? <><span className="mx-2 text-[#afb6b0]">·</span><Literal>{draft.landmark}</Literal></> : null}</span></p>
                <p className="mt-3 inline-flex items-center gap-1.5 rounded-md bg-[#f0f3f8] px-2.5 py-1.5 font-mono text-[10px] leading-5 text-[#536059]"><Icon name="save" className="h-3.5 w-3.5" />Saved on this device</p>
                <div className="mt-5 grid grid-cols-[minmax(0,1.45fr)_minmax(0,1fr)] gap-2">
                  <Link href="/add" className="flex min-h-12 items-center justify-center gap-2 rounded-xl bg-heritage px-2 text-xs font-semibold text-white hover:bg-heritage-deep focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="edit" className="h-4 w-4 shrink-0" />Continue Editing</Link>
                  <button type="button" onClick={() => setSummaryDraft(draft)} className="flex min-h-12 items-center justify-center gap-2 rounded-xl bg-[#f0f3f8] px-2 text-[#26392f] hover:bg-[#e7ede8]"><Icon name="book-open" className="h-4 w-4 shrink-0" /><span className="text-xs font-semibold">View Draft</span></button>
                </div>
              </article>
            ) : (
              <div className="rounded-[22px] border border-[#e0e5e1] bg-white px-5 py-8 text-center shadow-[0_4px_18px_rgba(27,67,50,0.05)]">
                <span className="mx-auto grid h-16 w-16 place-items-center rounded-full bg-heritage-soft text-heritage"><Icon name="edit" className="h-7 w-7" /></span>
                <h2 className="mt-4 font-serif text-xl font-bold text-heritage">{invalid ? "Your saved draft needs attention" : !storageAvailable ? "Drafts are unavailable on this device" : "No draft saved yet"}</h2>
                <p className="mx-auto mt-2 max-w-sm text-xs leading-6 text-[#59615c]">Start a contribution about a place, food, or living tradition in Sylhet.</p>
                <Link href="/add" className="mt-5 inline-flex min-h-12 items-center justify-center gap-2 rounded-xl bg-heritage px-6 text-xs font-semibold text-white hover:bg-heritage-deep"><Icon name="plus" className="h-4 w-4" />Add Heritage</Link>
              </div>
            )}
          </section>

          <section id="submissions-panel" role="tabpanel" aria-labelledby="submissions-tab" hidden={activeTab !== "submissions"} tabIndex={0} className="rounded-[22px] border border-[#e0e5e1] bg-white px-5 py-8 text-center shadow-[0_4px_18px_rgba(27,67,50,0.05)]">
            <span className="mx-auto grid h-16 w-16 place-items-center rounded-full bg-[#fff0ec] text-terracotta"><Icon name="archive" className="h-7 w-7" /></span>
            <h2 className="mt-4 font-serif text-xl font-bold text-heritage">Submission tracking is coming later</h2>
            <p className="mx-auto mt-2 max-w-sm text-xs leading-6 text-[#59615c]">This pilot does not send contributions to a server. Your saved draft remains available under Drafts.</p>
            <button type="button" onClick={() => { setActiveTab("drafts"); draftTabRef.current?.focus(); }} className="mt-5 inline-flex min-h-12 items-center justify-center gap-2 rounded-xl bg-heritage px-6 text-white hover:bg-heritage-deep"><Icon name="edit" className="h-4 w-4" /><span className="text-xs font-semibold">View Drafts</span></button>
            <div className="mt-2"><Link href="/submission-status" className="inline-flex min-h-12 items-center justify-center gap-2 rounded-xl px-4 text-xs font-semibold text-heritage underline decoration-[#aac2b2] underline-offset-4 hover:bg-heritage-soft focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="archive" className="h-4 w-4 shrink-0" />View Submission Status</Link></div>
          </section>
        </main>

        <nav aria-label="Mobile primary" className="fixed inset-x-3 bottom-[max(0.5rem,env(safe-area-inset-bottom))] z-30 mx-auto flex max-w-[430px] items-stretch rounded-2xl border border-[#e2e6e3] bg-white/96 p-1.5 shadow-[0_12px_30px_rgba(22,35,28,0.14)] backdrop-blur-md md:hidden">
          {navItems.map((item) => item.href ? <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[9px] font-medium ${item.active ? "bg-[#fff0ec] text-terracotta" : "text-[#626963]"}`}><span className={`grid h-7 w-7 place-items-center rounded-full ${item.active ? "bg-[#ffe1d6]" : ""}`}><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>{item.label}</Link> : <button key={item.label} type="button" onClick={() => comingLater(item.label)} className="flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[#626963]"><span className="grid h-7 w-7 place-items-center rounded-full"><Icon name={item.icon} className="h-[18px] w-[18px]" /></span><span className="text-[9px]">{item.label}</span></button>)}
        </nav>
      </div>
      {summaryDraft ? <DraftSummary draft={summaryDraft} onClose={() => setSummaryDraft(null)} /> : null}
      <div role="status" aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-[calc(6rem+env(safe-area-inset-bottom))] z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs leading-5 font-semibold text-white shadow-xl transition-opacity md:bottom-6 ${toast ? "opacity-100" : "opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
