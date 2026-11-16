"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useState } from "react";
import { Icon } from "@/components/icon";
import { AdminPublicationFrame } from "@/components/admin-publication-ui";
import { ContentStatusBadge, RecordPillarBadge } from "@/components/admin-records-ui";
import { mediaFocus as focus, mediaHeading as heading, mediaMeta as meta, mediaPanel as panel } from "@/lib/admin-media-styles";
import { contentStatuses, type RecordFilters } from "@/lib/admin-heritage-records";
import { filterPublicationRecords, initialPublicationFilters, publicationHref, publicationRecords } from "@/lib/publication-preview";

export function StatusManagerScreen() {
  const [filters, setFilters] = useState<RecordFilters>(initialPublicationFilters);
  const update = <K extends keyof RecordFilters>(key: K, value: RecordFilters[K]) => setFilters((current) => ({ ...current, [key]: value }));
  const records = filterPublicationRecords(filters);
  return <LocalizedContent><AdminPublicationFrame>
    <section aria-labelledby="status-title" className="space-y-2">
      <div className="flex min-w-0 flex-wrap items-start gap-x-5 gap-y-1"><h1 id="status-title" className="font-serif text-2xl font-semibold leading-8 text-heritage-deep">Status Manager</h1><p lang="bn" className="font-bangla text-base leading-7 text-[#a23e18]">স্থিতি ও প্রকাশনা ব্যবস্থাপনা</p></div>
      <p className="text-xs leading-6 text-[#414844]">Review record status and preview publication visibility.</p>
    </section>
    <section aria-labelledby="publication-disconnected-title" className="space-y-3 rounded-xl bg-[#e0e8fc] p-4">
      <div className="flex items-start gap-2"><Icon name="shield" className="mt-1 h-5 w-5 shrink-0 text-[#a23e18]" /><div className="min-w-0"><h2 id="publication-disconnected-title" className="text-sm font-semibold leading-6 text-ink">Publication workflow not connected</h2><p className="mt-1 text-xs leading-6 text-[#414844]">This screen shows local pilot records.</p></div></div>
      <p className="rounded-lg bg-white p-3 text-xs leading-6 text-[#414844]">Contribution approval, verification and publication are separate decisions. Source Reviewed does not mean officially verified.</p>
    </section>
    <section aria-label="Pilot record search and filters" className="space-y-3">
      <label htmlFor="publication-search" className="sr-only">Search pilot records</label><div className="flex min-w-0 items-center gap-2 rounded-lg bg-[#eef2ff] px-3"><Icon name="search" className="h-5 w-5 shrink-0 text-[#59615c]" /><input id="publication-search" type="search" autoComplete="off" value={filters.search} onChange={(event) => update("search", event.target.value)} placeholder="Search pilot records…" className={`min-h-12 w-full min-w-0 bg-transparent py-3 text-sm leading-6 text-ink ${focus}`} /></div>
      <div><div className="flex flex-wrap items-center justify-between gap-2"><p className={meta}>Pillar Filter</p><button type="button" onClick={() => setFilters({ ...initialPublicationFilters })} className={`min-h-12 rounded-lg px-2 py-2 text-xs leading-6 text-[#a23e18] underline underline-offset-4 ${focus}`}>Clear Filters</button></div><div role="group" aria-label="Publication pillar filter" className="flex min-w-0 flex-wrap gap-1.5">{(["All", "Places", "Food", "Culture"] as const).map((pillar) => <button key={pillar} type="button" aria-pressed={filters.pillar === pillar} onClick={() => update("pillar", pillar)} className={`min-h-12 max-w-full rounded-lg px-3 py-3 text-xs font-semibold leading-6 ${filters.pillar === pillar ? "bg-heritage text-white" : "bg-[#e0e8fc] text-heritage"} ${focus}`}>{pillar === "All" ? "All Pillars" : pillar}</button>)}</div></div>
      <div className="space-y-2"><p className={meta}>Current Content Status</p><div role="group" aria-label="Publication content status filter" className="flex min-w-0 flex-wrap gap-2">{(["All", ...contentStatuses] as const).map((status) => <button key={status} type="button" aria-pressed={filters.status === status} onClick={() => update("status", status)} className={`min-h-12 max-w-full rounded-lg px-3 py-3 text-xs leading-6 ${filters.status === status ? "bg-heritage text-white" : "bg-[#e0e8fc] text-heritage"} ${focus}`}>{status === "All" ? "All Statuses" : status}</button>)}</div></div>
    </section>
    <section aria-labelledby="publication-records-title" className="space-y-4">
      <div><div className="flex min-w-0 flex-wrap items-baseline justify-between gap-2"><h2 id="publication-records-title" className={heading}>Pilot Records</h2><p role="status" aria-label="Pilot record results" aria-live="polite" aria-atomic="true" className={meta}>{records.length} of {publicationRecords.length} local pilot records</p></div><p className="mt-1 text-xs leading-6 text-[#414844]">Content status comes from existing prototype fixtures. Publication metadata is not connected.</p></div>
      {!records.length ? <div className={`${panel} text-center`}><h3 className={heading}>No matching pilot records</h3><p className="mt-2 text-xs leading-6 text-[#414844]">Try another search or clear the filters.</p></div> : records.map((record) => <article key={record.id} aria-label={record.fields.title} data-publication-record={record.id} className="min-w-0 overflow-hidden rounded-xl border border-[#e5e8ee] bg-white shadow-[0_2px_6px_rgba(27,67,50,0.03)]">
        <div className="relative h-60 bg-[#e0e8fc] sm:h-72"><Image fill unoptimized sizes="(max-width: 639px) 100vw, 580px" src={record.image.src} alt={record.image.alt} loading="lazy" className={`h-full w-full ${record.imageFit === "contain" ? "object-contain" : "object-cover"}`} /><div aria-hidden="true" className="absolute inset-x-0 bottom-0 h-0.5 bg-gradient-to-r from-[#a23e18] via-[#fe8357] to-transparent" /></div>
        <div className="space-y-3 p-4"><div className="flex min-w-0 flex-wrap items-start gap-2"><RecordPillarBadge pillar={record.pillar} /><ContentStatusBadge status={record.status} /></div><div className="space-y-1"><h3 className={heading}>{record.fields.title}</h3>{record.fields.titleBangla && <p lang="bn" className="font-bangla text-base leading-7 text-[#a23e18]">{record.fields.titleBangla}</p>}<p className="flex items-start gap-1.5 text-xs leading-6 text-[#414844]"><Icon name="location" className="mt-1 h-4 w-4 shrink-0 text-[#a23e18]" /><span>{record.location}</span></p></div>
          <div className="space-y-1 rounded-lg bg-[#eef2ff] p-3"><p className={meta}>Workflow Status</p><p className="font-mono text-[10px] leading-5 text-[#a23e18]">Publication workflow: Not connected</p></div>
          <Link href={publicationHref(record.id)} aria-label={`Open Publication Preview: ${record.fields.title}`} className={`flex min-h-12 w-full min-w-0 items-start justify-center gap-2 rounded-lg bg-heritage px-3 py-3 text-center text-xs font-semibold leading-6 text-white ${focus}`}><Icon name="eye" className="mt-1 h-4 w-4 shrink-0" /><span>Open Publication Preview</span></Link>
        </div>
      </article>)}
    </section>
  </AdminPublicationFrame></LocalizedContent>;
}
