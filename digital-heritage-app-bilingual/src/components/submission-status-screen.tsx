"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState, type KeyboardEvent } from "react";
import { Icon, type IconName } from "@/components/icon";
import { demoDataStatus } from "@/lib/heritage-data";

type StatusView = "pilot" | "preview";

const navItems: { label: string; icon: IconName; href?: string; active?: boolean }[] = [
  { label: "Explore", icon: "home", href: "/" },
  { label: "Places", icon: "building", href: "/places" },
  { label: "Map", icon: "map" },
  { label: "Add", icon: "plus", href: "/add", active: true },
  { label: "Registry", icon: "archive", href: "/registry" },
];

// Presentation-only example, never a saved draft or an actual submission.
// No timestamps, tracking identifiers, reviewers or decisions are fabricated.
const workflowPreview = {
  dataStatus: demoDataStatus,
  purpose: "ILLUSTRATIVE_WORKFLOW_ONLY",
  title: "Example heritage contribution",
  pillar: "Places",
  location: "Sylhet pilot",
} as const;

const journey = [
  { label: "Draft", detail: "A contribution is prepared before submission.", illustratedCurrent: false },
  { label: "Submitted", detail: "A contribution enters review when submission services are connected.", illustratedCurrent: false },
  { label: "Under Review", detail: "An authorized reviewer considers the contribution.", illustratedCurrent: true },
] as const;

const outcomes: { label: string; detail: string; icon: IconName; color: string }[] = [
  { label: "Changes Requested", detail: "The contributor may be asked for clarification or additional information, then return to review.", icon: "edit", color: "text-[#a44225]" },
  { label: "Approved", detail: "The contribution is approved after review. Publication remains a separate decision.", icon: "check", color: "text-heritage" },
  { label: "Rejected", detail: "The contribution is not approved. Reviewer feedback may explain the decision.", icon: "x", color: "text-[#59615c]" },
];

export function SubmissionStatusScreen() {
  const [view, setView] = useState<StatusView>("pilot");
  const [toast, setToast] = useState("");
  const pilotRef = useRef<HTMLButtonElement>(null);
  const previewRef = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 3000);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const comingLater = (label: string) => setToast(`${label} will be available in a later build step.`);
  const navigateViews = (event: KeyboardEvent<HTMLButtonElement>) => {
    if (!["ArrowLeft", "ArrowRight", "Home", "End"].includes(event.key)) return;
    event.preventDefault();
    const next: StatusView = event.key === "Home" ? "pilot" : event.key === "End" ? "preview" : view === "pilot" ? "preview" : "pilot";
    setView(next);
    (next === "pilot" ? pilotRef : previewRef).current?.focus();
  };

  return (
    <LocalizedContent><div data-submission-status-screen className="min-h-screen bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1180px] bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-18 items-center justify-between gap-2 px-3 py-2.5 sm:px-5 lg:px-8">
            <div className="flex min-w-0 items-center gap-1.5">
              <Link href="/my-submissions" aria-label="Back to My Submissions" className="grid h-12 w-12 shrink-0 place-items-center rounded-xl text-[#344039] hover:bg-[#f2f4f3] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="arrow-left" className="h-5 w-5" /></Link>
              <Link href="/" className="flex min-w-0 items-center gap-2 rounded-lg focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta">
                <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={40} height={40} className="h-9 w-9 shrink-0 object-contain" priority />
                <span className="min-w-0 [overflow-wrap:anywhere]"><span className="block text-[13px] font-bold leading-[18px] text-heritage sm:text-[15px]">Digital Heritage Ecosystem</span><span className="block text-[10px] font-semibold leading-4 text-terracotta">Submission Status</span></span>
              </Link>
            </div>
            <nav aria-label="Primary" className="hidden shrink-0 items-center gap-1 md:flex">
              {navItems.map((item) => item.href ? <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-12 items-center rounded-lg px-2.5 text-xs font-semibold focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta lg:px-3 lg:text-sm ${item.active ? "bg-[#fff0ec] text-terracotta" : "text-[#626963] hover:bg-[#f3f5f4]"}`}>{item.label}</Link> : <button key={item.label} type="button" onClick={() => comingLater(item.label)} className="min-h-12 rounded-lg px-2.5 text-[#626963] hover:bg-[#f3f5f4] lg:px-3"><span className="text-xs lg:text-sm">{item.label}</span></button>)}
            </nav>
            <Link href="/profile" aria-label="Open profile" className="grid h-12 w-12 shrink-0 place-items-center rounded-xl bg-[#0d2f23] text-white hover:bg-heritage focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="user" className="h-5 w-5" /></Link>
          </div>
          <div className="flex min-h-9 flex-wrap items-center justify-between gap-1 border-t border-[#f0f1f0] px-4 py-1.5 text-[10px] sm:px-6 lg:px-9">
            <span className="flex items-center gap-1.5 font-mono font-semibold uppercase tracking-[0.06em] text-terracotta"><Icon name="location" className="h-3.5 w-3.5" />Sylhet pilot</span>
            <span className="font-semibold text-[#536059]">Local prototype</span>
          </div>
        </header>

        <main className="mx-auto min-w-0 max-w-[980px] space-y-4 px-3 pb-[calc(7rem+env(safe-area-inset-bottom))] pt-3 [overflow-wrap:anywhere] sm:px-5 md:pb-14 lg:px-8">
          <div role="tablist" aria-label="Tracking view mode" className="grid grid-cols-2 gap-1.5 rounded-2xl border border-[#e1e7e3] bg-[#eaf0ed] p-1.5">
            {(["pilot", "preview"] as const).map((item) => <button ref={item === "pilot" ? pilotRef : previewRef} key={item} id={`status-${item}-tab`} type="button" role="tab" aria-selected={view === item} aria-controls={`status-${item}-panel`} tabIndex={view === item ? 0 : -1} onClick={() => setView(item)} onKeyDown={navigateViews} className={`flex min-h-16 min-w-0 flex-col items-center justify-center gap-1 rounded-xl px-2 py-2 transition-colors ${view === item ? "bg-white text-heritage shadow-sm" : "text-[#59615c] hover:bg-white/60"}`}>
              <span className="flex items-center justify-center gap-1.5 text-center text-xs font-semibold leading-5"><Icon name={item === "pilot" ? "archive" : "book-open"} className="hidden h-4 w-4 shrink-0 text-terracotta sm:block" /><span>{item === "pilot" ? "Tracking Not Connected" : "Workflow Preview"}</span></span>
              <span className="font-mono text-[9px] leading-4">{item === "pilot" ? "Current pilot" : "Example only"}</span>
            </button>)}
          </div>

          <section className="relative overflow-hidden rounded-[22px] border-t-[3px] border-terracotta bg-heritage p-5 text-white shadow-[0_10px_28px_rgba(27,67,50,0.14)] sm:p-6">
            <div aria-hidden="true" className="pointer-events-none absolute -bottom-10 -right-6 grid h-40 w-40 place-items-center rounded-full border border-white/10"><Icon name="archive" className="h-24 w-24 text-white/10" /></div>
            <div className="relative">
              <span className="inline-flex rounded-md bg-white/10 px-2 py-1 font-mono text-[9px] font-semibold uppercase tracking-[0.08em] text-[#c1ecd4]">Contributor workspace</span>
              <h1 className="mt-2 font-serif text-[26px] font-bold leading-tight sm:text-3xl">Submission Status</h1>
              <p lang="bn" className="font-bangla mt-1 text-lg leading-7 text-[#c1ecd4]">জমাদানের অবস্থা</p>
              <p className="mt-2 max-w-xl text-xs leading-6 text-[#e8f2ec] sm:text-sm">Follow the review and publication journey of your heritage contribution.</p>
            </div>
          </section>

          <section id="status-pilot-panel" role="tabpanel" aria-labelledby="status-pilot-tab" hidden={view !== "pilot"} tabIndex={0} className="min-w-0 space-y-4 rounded-[22px]">
            <aside role="note" aria-labelledby="pilot-status-notice" className="flex items-start gap-3 rounded-2xl border border-[#dce5df] bg-[#eaf1ed] p-4">
              <Icon name="book-open" className="mt-0.5 h-5 w-5 shrink-0 text-terracotta" />
              <div><h2 id="pilot-status-notice" className="text-xs font-semibold text-heritage">Pilot Phase Notice</h2><p className="mt-1 text-xs leading-6 text-[#4f5d54]">Pilot mode: submission tracking is not connected. Drafts are saved on this device.</p></div>
            </aside>
            <div className="rounded-[22px] border border-[#e0e5e1] bg-white px-5 py-6 text-center shadow-[0_4px_18px_rgba(27,67,50,0.05)] sm:p-7">
              <span className="mx-auto grid h-16 w-16 place-items-center rounded-2xl bg-[#edf2ef] text-heritage"><Icon name="archive" className="h-8 w-8" /></span>
              <h2 className="mx-auto mt-4 max-w-md font-serif text-xl font-bold leading-7 text-heritage">Submission tracking is coming later</h2>
              <p className="mx-auto mt-2 max-w-md text-xs leading-6 text-[#59615c]">This pilot does not send contributions to a server. Continue working on your saved draft in My Submissions.</p>
              <div className="mx-auto mt-5 grid max-w-lg gap-2.5 sm:grid-cols-2">
                <Link href="/my-submissions" className="flex min-h-12 items-center justify-center gap-2 rounded-xl bg-heritage px-4 text-xs font-semibold text-white hover:bg-heritage-deep focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="archive" className="h-4 w-4 shrink-0" />View My Drafts</Link>
                <Link href="/add" className="flex min-h-12 items-center justify-center gap-2 rounded-xl bg-[#f0f3f8] px-4 text-xs font-semibold text-heritage hover:bg-[#e7ede8] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="plus" className="h-4 w-4 shrink-0" />Add Heritage</Link>
              </div>
              <p className="mt-5 flex items-center justify-center gap-1.5 font-mono text-[10px] leading-5 text-[#59615c]"><Icon name="save" className="h-3.5 w-3.5 shrink-0" />Local drafts only · Tracking not connected</p>
            </div>
            <p className="flex items-start gap-2 rounded-2xl bg-[#edf1f5] p-4 text-[11px] leading-6 text-[#59615c]"><Icon name="book-open" className="mt-1 h-4 w-4 shrink-0" /><span>Saved drafts are local and unverified. Viewing this screen does not submit or publish them.</span></p>
          </section>

          <section id="status-preview-panel" role="tabpanel" aria-labelledby="status-preview-tab" hidden={view !== "preview"} tabIndex={0} data-content-status={workflowPreview.dataStatus} data-preview-purpose={workflowPreview.purpose} className="min-w-0 space-y-4 rounded-[22px]">
            <aside role="note" aria-labelledby="workflow-preview-notice" className="rounded-2xl border border-[#f0d2bd] bg-[#fff0e5] p-4 text-[#68321d]">
              <h2 id="workflow-preview-notice" className="flex items-start gap-2 text-xs font-bold leading-5"><Icon name="book-open" className="mt-0.5 h-4 w-4 shrink-0" /><span>Workflow Preview — Example Only</span></h2>
              <p className="mt-1.5 text-xs leading-6">This is a design preview, not a real submission or review decision.</p>
            </aside>
            <section aria-labelledby="example-contribution-title" className="rounded-[22px] border border-[#e0e5e1] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.05)]">
              <div className="flex flex-wrap items-center justify-between gap-2"><span className="font-mono text-[9px] uppercase tracking-widest text-[#59615c]">Illustrative contribution</span><span className="rounded-full bg-[#ffdad0] px-3 py-1 text-[10px] font-semibold leading-5 text-[#7c301b]">Under Review — Preview</span></div>
              <h2 id="example-contribution-title" className="mt-3 font-serif text-xl font-bold leading-7 text-heritage">{workflowPreview.title}</h2>
              <div className="mt-3 flex flex-wrap gap-2 font-mono text-[10px] leading-5"><span className="inline-flex items-center gap-1.5 rounded-md bg-heritage-soft px-2.5 py-1 text-heritage"><Icon name="building" className="h-3.5 w-3.5" />{workflowPreview.pillar}</span><span className="inline-flex items-center gap-1.5 rounded-md bg-[#f0f3f8] px-2.5 py-1 text-[#59615c]"><Icon name="location" className="h-3.5 w-3.5 text-terracotta" />{workflowPreview.location}</span></div>
            </section>
            <div className="grid min-w-0 gap-4 lg:grid-cols-[minmax(0,1.35fr)_minmax(0,1fr)] lg:items-start">
              <section aria-labelledby="review-journey-title" className="min-w-0 rounded-[22px] border border-[#e0e5e1] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.05)]">
                <div className="flex flex-wrap items-center justify-between gap-2"><h3 id="review-journey-title" className="font-serif text-xl font-bold text-heritage">Review Journey</h3><span className="font-mono text-[9px] uppercase tracking-wider text-[#59615c]">Illustrated stages</span></div>
                <ol aria-label="Illustrative review stages" className="mt-4">
                  {journey.map((step, index) => <li key={step.label} className="relative pb-5 last:pb-0">
                    {index < journey.length - 1 ? <span aria-hidden="true" className="absolute left-[19px] top-10 bottom-0 w-0.5 bg-[#dfe7e1]" /> : null}
                    <div className={`relative flex items-start gap-3 rounded-xl ${step.illustratedCurrent ? "bg-[#fff3ed] p-2 -mx-2" : ""}`}>
                      <span aria-hidden="true" className={`grid h-10 w-10 shrink-0 place-items-center rounded-full ${step.illustratedCurrent ? "bg-[#b74026] text-white" : "bg-heritage-soft text-heritage"}`}><Icon name={step.illustratedCurrent ? "archive" : "check"} className="h-4 w-4" /></span>
                      <div className="min-w-0 flex-1"><div className="flex flex-wrap items-start justify-between gap-x-2 gap-y-0.5"><h4 className={`text-xs font-bold leading-5 ${step.illustratedCurrent ? "text-[#a44225]" : "text-heritage"}`}>{index + 1}. {step.label}</h4><span className="font-mono text-[9px] leading-5 text-[#59615c]">{step.illustratedCurrent ? "Current in example" : "Completed in example"}</span></div><p className="mt-0.5 text-[11px] leading-6 text-[#59615c]">{step.detail}</p></div>
                    </div>
                  </li>)}
                </ol>
                <section aria-labelledby="review-outcomes-title" className="mt-5 rounded-2xl bg-[#f0f4f1] p-3">
                  <h4 id="review-outcomes-title" className="text-xs font-bold leading-5 text-heritage">Possible Review Outcomes</h4>
                  <p className="mt-1 text-[11px] leading-6 text-[#59615c]">These are alternative outcomes of a review, not consecutive completed stages. Requested changes may return to review.</p>
                  <ul aria-label="Alternative review outcomes" className="mt-3 space-y-2">
                    {outcomes.map((outcome) => <li key={outcome.label} className="flex items-start gap-2.5 rounded-xl border border-[#e2e8e3] bg-white p-3"><Icon name={outcome.icon} className={`mt-0.5 h-5 w-5 shrink-0 ${outcome.color}`} /><div className="min-w-0"><h5 className={`text-xs font-bold leading-5 ${outcome.color}`}>{outcome.label}</h5><p className="mt-1 text-[11px] leading-6 text-[#59615c]">{outcome.detail}</p></div></li>)}
                  </ul>
                </section>
              </section>
              <div className="min-w-0 space-y-4">
                <section aria-labelledby="publication-decision-title" className="rounded-[22px] border border-[#dce5df] bg-[#eaf1ed] p-5">
                  <span className="font-mono text-[9px] uppercase tracking-wider text-[#59615c]">Only if approved</span>
                  <h3 id="publication-decision-title" className="mt-2 font-serif text-xl font-bold leading-7 text-heritage">Publication Decision</h3>
                  <div aria-label="Post-approval publication path" className="mt-3 grid grid-cols-[minmax(0,1fr)_auto_minmax(0,1fr)] items-center gap-2 rounded-xl border border-[#e1e7e2] bg-white p-3 text-center text-xs font-semibold leading-6 text-heritage"><span>Publication Decision</span><Icon name="arrow-right" className="h-4 w-4" /><span>Published</span></div>
                  <p className="mt-3 text-xs leading-6 text-[#44574b]">Approval does not automatically publish a record. Public visibility requires a separate authorized decision.</p>
                </section>
                <section aria-labelledby="reviewer-feedback-title" className="flex items-start gap-3 rounded-[22px] border border-[#e0e5e1] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.05)]"><Icon name="book-open" className="mt-0.5 h-5 w-5 shrink-0 text-[#6a746d]" /><div><h3 id="reviewer-feedback-title" className="text-xs font-bold text-heritage">Reviewer Feedback</h3><p className="mt-1 text-xs leading-6 text-[#59615c]">Reviewer feedback is not connected in this pilot.</p></div></section>
                <Link href="/my-submissions" className="flex min-h-12 items-center justify-center gap-2 rounded-xl border border-[#dce5df] bg-white px-4 text-xs font-semibold text-heritage hover:bg-heritage-soft focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta"><Icon name="arrow-left" className="h-4 w-4 shrink-0" />Back to My Drafts</Link>
                <p className="px-1 text-[11px] leading-6 text-[#59615c]">This example is separate from your saved draft. It creates no submission, review decision, or published record.</p>
              </div>
            </div>
          </section>
        </main>

        <nav aria-label="Mobile primary" className="fixed inset-x-3 bottom-[max(0.5rem,env(safe-area-inset-bottom))] z-30 mx-auto flex max-w-[430px] items-stretch rounded-2xl border border-[#e2e6e3] bg-white/96 p-1.5 shadow-[0_12px_30px_rgba(22,35,28,0.14)] backdrop-blur-md md:hidden">
          {navItems.map((item) => item.href ? <Link key={item.label} href={item.href} aria-current={item.active ? "page" : undefined} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 font-medium focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta ${item.active ? "bg-[#fff0ec] text-terracotta" : "text-[#626963]"}`}><span className={`grid h-7 w-7 place-items-center rounded-full ${item.active ? "bg-[#ffe1d6]" : ""}`}><Icon name={item.icon} className="h-[18px] w-[18px]" /></span><span className="block max-w-full text-center text-[9px] leading-4 [overflow-wrap:anywhere]">{item.label}</span></Link> : <button key={item.label} type="button" onClick={() => comingLater(item.label)} className="flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[#626963]"><span className="grid h-7 w-7 place-items-center rounded-full"><Icon name={item.icon} className="h-[18px] w-[18px]" /></span><span className="block max-w-full text-center text-[9px] leading-4 [overflow-wrap:anywhere]">{item.label}</span></button>)}
        </nav>
      </div>
      <div role="status" aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-[calc(6rem+env(safe-area-inset-bottom))] z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs leading-5 font-semibold text-white shadow-xl transition-opacity md:bottom-6 ${toast ? "opacity-100" : "opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
