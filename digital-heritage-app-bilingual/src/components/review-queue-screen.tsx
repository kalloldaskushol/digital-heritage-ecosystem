"use client";

import { LocalizedContent } from '@/components/language-provider';
import Link from "next/link";
import { useState } from "react";
import { AdminWorkspaceChrome, adminDeferredMessage, adminFocus } from "@/components/admin-workspace-chrome";
import { Icon, type IconName } from "@/components/icon";
import { locationScopes } from "@/lib/heritage-data";
import { sampleReviewHref } from "@/lib/submission-review-preview";
import { defaultQueueFilters, filterReviewQueue, reviewQueueSamples, reviewStatuses, type QueueFilters, type QueuePillar, type ReviewQueueSample, type ReviewStatus } from "@/lib/review-queue-preview";

const route = "/admin/review-queue";
const panel = "min-w-0 rounded-[22px] border border-[#e5e8ee] bg-white p-4 shadow-[0_2px_6px_rgba(27,67,50,0.03)] sm:p-5 lg:p-6";
const pillarIcons: Record<QueuePillar, IconName> = { Food: "bowl", Places: "building", Culture: "community" };
const statusColors: Record<ReviewStatus, string> = {
  Submitted: "bg-[#e6edfc] text-[#244936]",
  "Under Review": "bg-[#ffdbcf] text-[#73300d]",
  "Changes Requested": "bg-[#ffdbcf] text-[#822801]",
  Approved: "bg-[#dde9e0] text-heritage",
  Rejected: "bg-[#eef2ff] text-[#414844]",
};

function StatusBadge({ status }: { status: ReviewStatus }) {
  return <LocalizedContent><span className={`inline-block max-w-full rounded-full px-2.5 py-1 text-[11px] font-semibold leading-5 ${statusColors[status]}`}>{status}</span></LocalizedContent>;
}
function PillarBadge({ pillar }: { pillar: QueuePillar }) {
  return <LocalizedContent><span className="inline-flex max-w-full items-center gap-1.5 rounded-full bg-[#eef2ff] px-2.5 py-1 text-[11px] font-semibold leading-5 text-heritage"><Icon name={pillarIcons[pillar]} className="h-4 w-4 shrink-0" />{pillar}</span></LocalizedContent>;
}

export function ReviewQueueScreen({ samplePreview }: { samplePreview: boolean }) {
  const [filters, setFilters] = useState<QueueFilters>(defaultQueueFilters);
  const [feedback, setFeedback] = useState("");
  const samples = filterReviewQueue(samplePreview ? reviewQueueSamples : [], filters);
  const defer = (label: string) => setFeedback(adminDeferredMessage(label));
  const update = <K extends keyof QueueFilters>(key: K, value: QueueFilters[K]) => {
    setFilters((current) => ({ ...current, [key]: value }));
    setFeedback("");
  };
  const clear = () => { setFilters({ ...defaultQueueFilters }); setFeedback(""); };
  const reviewAction = (sample: ReviewQueueSample) => <Link href={sampleReviewHref(sample.key)} aria-label={`Review Contribution: ${sample.title}`} aria-describedby="queue-preview-notice" className={`flex min-h-12 w-full min-w-0 items-center justify-center gap-2 rounded-lg bg-[#a23e18] px-3 py-3 text-xs font-semibold leading-6 text-white hover:bg-[#822801] lg:text-[11px] ${adminFocus}`}><span>Review Contribution</span><Icon name="arrow-right" className="h-4 w-4 shrink-0" /></Link>;

  return (
    <LocalizedContent><div data-review-queue-screen data-admin-workspace-screen className="min-h-screen bg-[#edf0f5] [overflow-wrap:anywhere]">
      <div className="relative mx-auto min-h-screen max-w-[1440px] bg-parchment lg:pl-60">
        <AdminWorkspaceChrome active="Review Queue" onDeferred={defer} />
        <main id="admin-main" tabIndex={-1} className="min-w-0 space-y-4 px-3 py-3 outline-none sm:space-y-5 sm:px-5 sm:py-5 lg:space-y-6 lg:px-7 lg:py-6">
          <div className="flex min-w-0 flex-wrap items-center gap-2 font-mono text-[9px] leading-5 text-[#414844]"><span className="rounded-md bg-[#e0e8fc] px-2 py-1 uppercase tracking-wide">Sylhet Pilot · Prototype workspace</span><span className="inline-flex items-center gap-1 rounded-md bg-[#e6edfc] px-2 py-1"><Icon name="lock" className="h-3 w-3 shrink-0" />No scope assigned</span></div>
          <section aria-labelledby="queue-title" className="min-w-0 rounded-[22px] border-t-[3px] border-[#a23e18] bg-heritage-deep p-4 text-white shadow-[0_4px_8px_rgba(27,67,50,0.08)] sm:p-5 lg:p-6">
            <div className="flex min-w-0 flex-wrap items-center justify-between gap-4"><div className="min-w-0 flex-1 basis-64"><p className="font-mono text-[9px] uppercase leading-5 tracking-widest text-[#a5d0b9]">Administrative workspace</p><div className="mt-1 flex flex-wrap items-baseline gap-x-3 gap-y-1"><h1 id="queue-title" className="font-serif text-[24px] font-bold leading-8 lg:text-[28px] lg:leading-9">Review Queue</h1><p lang="bn" className="font-bangla text-base leading-7 text-[#a5d0b9] lg:text-lg">পর্যালোচনা তালিকা</p></div><p className="mt-2 max-w-2xl text-xs leading-6 text-[#e8f2ec] lg:text-sm">Review contributions before they become heritage records.</p></div><div className="hidden items-center gap-3 rounded-xl bg-white/10 px-4 py-3 lg:flex"><Icon name="archive" className="h-6 w-6 shrink-0 text-[#a5d0b9]" /><div><p className="font-mono text-[9px] uppercase leading-5 text-[#a5d0b9]">Queue connection</p><p className="text-sm font-semibold leading-6">Disconnected</p></div></div></div>
          </section>

          <aside id="queue-preview-notice" aria-labelledby="queue-notice-title" className={`flex min-w-0 items-start gap-3 rounded-xl p-4 sm:p-5 ${samplePreview ? "bg-[#fce9e4]" : "bg-[#e6edfc]"}`}>
            <Icon name="shield" className="mt-1 h-5 w-5 shrink-0 text-[#a23e18]" /><div className="min-w-0"><h2 id="queue-notice-title" className={samplePreview ? "font-mono text-[10px] font-semibold uppercase leading-6 tracking-wide text-[#822801]" : "text-xs font-semibold leading-6 text-ink sm:text-sm"}>{samplePreview ? "Sample contributions — preview only" : "Prototype workspace — no live submissions or administrative permissions are connected."}</h2><p className="mt-1 text-xs leading-6 text-[#414844]">{samplePreview ? "Illustrative preview of incoming contributions. No real contributor identities, tracking numbers, dates or reviewer decisions are shown. These are not your saved drafts or actual submissions." : "Contributions will appear when submission services are connected. Viewing this workspace does not grant review access."}</p><div className="mt-2 flex min-w-0 flex-wrap items-center justify-between gap-2"><p className="font-mono text-[10px] leading-5 text-[#414844]">Sylhet Pilot · No scope assigned.</p>{samplePreview && <Link href={route} className={`inline-flex min-h-12 items-center gap-1.5 rounded-lg text-xs font-semibold leading-6 text-[#822801] ${adminFocus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" />Back to disconnected queue</Link>}</div></div>
          </aside>

          <section aria-label="Queue search and filters" className={`${panel} space-y-3`}>
            <div className="grid min-w-0 gap-3 xl:grid-cols-[minmax(0,1fr)_auto]">
              <div className="relative min-w-0"><label htmlFor="queue-search" className="sr-only">Search contributions</label><Icon name="search" className="pointer-events-none absolute left-3 top-1/2 h-5 w-5 -translate-y-1/2 text-[#59615c]" /><input id="queue-search" type="search" autoComplete="off" value={filters.search} onChange={(event) => update("search", event.target.value)} placeholder="Search contributions…" className={`min-h-12 w-full min-w-0 rounded-xl border border-transparent bg-[#eef2ff] py-3 pl-10 pr-3 text-sm leading-6 text-ink placeholder:text-[#59615c] ${adminFocus}`} /></div>
              <div role="group" aria-label="Pillar filter" className="flex min-w-0 flex-wrap gap-2">{(["All", "Food", "Places", "Culture"] as const).map((pillar) => <button key={pillar} type="button" aria-pressed={filters.pillar === pillar} onClick={() => update("pillar", pillar)} className={`flex min-h-12 min-w-12 items-center justify-center gap-1.5 rounded-xl px-3 py-2 text-xs font-semibold leading-6 ${filters.pillar === pillar ? "bg-heritage-deep text-white" : "bg-[#eef2ff] text-heritage"} ${adminFocus}`}>{pillar !== "All" && <Icon name={pillarIcons[pillar]} className="h-4 w-4 shrink-0" />}<span>{pillar}</span></button>)}</div>
            </div>
            <div className="flex min-w-0 flex-wrap items-end gap-3">
              <label className="min-w-0 flex-1 basis-40 space-y-1"><span className="block font-mono text-[10px] uppercase leading-5 text-[#414844]">Status</span><select aria-label="Status filter" value={filters.status} onChange={(event) => update("status", event.target.value as QueueFilters["status"])} className={`min-h-12 w-full min-w-0 rounded-xl border border-transparent bg-[#eef2ff] px-3 py-2 text-xs leading-6 text-ink ${adminFocus}`}><option value="All">All statuses</option>{reviewStatuses.map((status) => <option key={status} value={status}>{status}</option>)}</select></label>
              <label className="min-w-0 flex-1 basis-40 space-y-1"><span className="block font-mono text-[10px] uppercase leading-5 text-[#414844]">Area</span><select aria-label="Area filter" value={filters.area} onChange={(event) => update("area", event.target.value)} className={`min-h-12 w-full min-w-0 rounded-xl border border-transparent bg-[#eef2ff] px-3 py-2 text-xs leading-6 text-ink ${adminFocus}`}><option value="all">All pilot areas</option><option value="sylhet-pilot">Sylhet Pilot</option>{locationScopes.map((scope) => <option key={scope.id} value={scope.id}>{scope.area}</option>)}</select></label>
              <button type="button" onClick={clear} className={`ml-auto flex min-h-12 items-center justify-center gap-1.5 rounded-lg px-3 py-2 text-xs font-semibold leading-6 text-[#a23e18] ${adminFocus}`}><Icon name="history" className="h-4 w-4 shrink-0" />Clear Filters</button>
            </div>
          </section>

          <div role="status" aria-label="Workspace feedback" aria-live="polite" aria-atomic="true" className={feedback ? "" : "sr-only"}>{feedback && <p className="rounded-xl border border-[#d0dfd5] bg-[#eaf1ed] p-4 text-xs font-semibold leading-6 text-heritage">{feedback}</p>}</div>

          <section aria-labelledby="queue-results-title" className="min-w-0 space-y-3">
            <div className="flex flex-wrap items-baseline justify-between gap-2 px-1"><h2 id="queue-results-title" className="font-serif text-xl font-bold leading-7 text-heritage">{samplePreview ? "Sample contributions" : "Contribution Queue"}</h2><p role="status" aria-label="Queue results" aria-live="polite" aria-atomic="true" className="font-mono text-[10px] leading-5 text-[#414844]">{samplePreview ? `Showing ${samples.length} of 3 sample contributions` : "Queue disconnected · Count unavailable"}</p></div>
            {!samplePreview ? <div className={`${panel} flex flex-col items-center gap-3 py-8 text-center lg:py-12`}><span aria-hidden="true" className="grid h-20 w-20 place-items-center rounded-2xl bg-[#eef2ff] text-heritage"><Icon name="archive" className="h-9 w-9" /></span><h3 className="max-w-lg font-serif text-xl font-semibold leading-7 text-ink">No live review queue is connected.</h3><p className="max-w-lg text-xs leading-6 text-[#414844] sm:text-sm">Citizen contributions will appear here when submission services are connected. Review access depends on assigned scope and permissions.</p><Link href={`${route}?preview=samples`} className={`mt-2 inline-flex min-h-12 items-center justify-center gap-2 rounded-lg bg-[#e0e8fc] px-4 py-3 text-xs font-semibold leading-6 text-heritage ${adminFocus}`}>View illustrative samples<Icon name="arrow-right" className="h-4 w-4 shrink-0" /></Link></div> : samples.length === 0 ? <div className={`${panel} space-y-3 py-8 text-center`}><Icon name="search" className="mx-auto h-8 w-8 text-heritage" /><h3 className="font-serif text-xl font-semibold leading-7 text-ink">No matching sample contributions</h3><p className="text-xs leading-6 text-[#414844]">Try another search or clear your filters. Sample locations are regional placeholders, not assigned local areas.</p><button type="button" onClick={clear} className={`min-h-12 rounded-lg bg-[#e0e8fc] px-4 py-3 text-xs font-semibold leading-6 text-heritage ${adminFocus}`}>Clear Filters</button></div> : <>
              <div className="space-y-3 lg:hidden">{samples.map((sample) => <article key={sample.key} aria-label={sample.title} className={`${panel} space-y-3`}><div className="flex flex-wrap items-center justify-between gap-2"><PillarBadge pillar={sample.pillar} /><StatusBadge status={sample.status} /></div><div className="space-y-1"><p className="font-mono text-[10px] leading-5 text-[#59615c]">Sample contribution · {sample.location}</p><h3 className="font-serif text-xl font-semibold leading-7 text-heritage-deep">{sample.title}</h3><p className="text-xs leading-6 text-[#414844]">{sample.description}</p></div><p className="flex items-start gap-2 rounded-lg bg-[#eef2ff] p-3 text-xs leading-6 text-[#414844]"><Icon name="check" className="mt-1 h-4 w-4 shrink-0 text-[#a23e18]" /><span>{sample.note}</span></p>{reviewAction(sample)}</article>)}</div>
              <div className="hidden min-w-0 rounded-xl border border-[#e5e8ee] bg-white shadow-sm lg:block"><table className="w-full table-fixed border-collapse text-left text-xs leading-6"><caption className="sr-only">Illustrative sample contributions, not a live review queue</caption><colgroup><col className="w-[31%]" /><col className="w-[12%]" /><col className="w-[14%]" /><col className="w-[18%]" /><col className="w-[25%]" /></colgroup><thead className="bg-[#eef2ff] font-mono text-[10px] uppercase leading-5 text-heritage"><tr>{["Contribution title", "Pillar", "Location", "Status", "Action"].map((label) => <th key={label} scope="col" className="p-3 font-semibold">{label}</th>)}</tr></thead><tbody>{samples.map((sample) => <tr key={sample.key} className="border-t border-[#e5e8ee] align-top hover:bg-[#f8f9ff]"><th scope="row" className="space-y-2 p-3 font-normal"><span className="block font-serif text-base font-semibold leading-7 text-ink">{sample.title}</span><span className="block text-[11px] leading-6 text-[#59615c]">{sample.note}</span></th><td className="p-3"><PillarBadge pillar={sample.pillar} /></td><td className="p-3">{sample.location}</td><td className="p-3"><StatusBadge status={sample.status} /></td><td className="p-3">{reviewAction(sample)}</td></tr>)}</tbody></table></div>
              <p className="px-2 text-center text-xs leading-6 text-[#59615c]">Review decisions belong in the individual review screen. No review or publication actions are connected here.</p>
            </>}
          </section>

          <section aria-labelledby="queue-guidance-title" className="min-w-0 rounded-xl bg-[#e6edfc] p-4 sm:p-5 lg:p-6"><h2 id="queue-guidance-title" className="flex items-start gap-2 text-sm font-semibold leading-7 text-heritage"><Icon name="shield" className="mt-1 h-5 w-5 shrink-0" /><span>Reviewer Guidelines &amp; Protocol</span></h2><ul className="mt-3 grid min-w-0 gap-3 lg:grid-cols-2">{["Approval and publication are separate decisions.", "Review access depends on assigned scope and permissions.", "Sensitive cultural information may require restricted visibility.", "Only Super Admin can assign geographic scope and permissions."].map((text) => <li key={text} className="flex items-start gap-2 text-xs leading-6 text-[#414844]"><Icon name="check" className="mt-1 h-4 w-4 shrink-0 text-heritage" /><span className="min-w-0">{text}</span></li>)}</ul></section>
          <p className="px-2 py-3 text-center font-mono text-[10px] leading-6 text-[#414844]">Local prototype — no administrative changes are sent to a server.</p>
        </main>
      </div>
    </div></LocalizedContent>
  );
}
