"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useState } from "react";
import { Icon } from "@/components/icon";
import { adminFocus } from "@/components/admin-workspace-chrome";
import { RecordPillarBadge, recordPillarIcons } from "@/components/admin-records-ui";
import { AdminMediaFrame } from "@/components/admin-media-ui";
import { mediaHeading, mediaMeta } from "@/lib/admin-media-styles";
import { adminMediaRecords, filterAdminMedia, mediaDetailHref } from "@/lib/admin-media-library";
import type { RecordPillar } from "@/lib/admin-heritage-records";

export function MediaLibraryScreen() {
  const [search, setSearch] = useState("");
  const [pillar, setPillar] = useState<"All" | RecordPillar>("All");
  const records = filterAdminMedia(search, pillar);
  const clear = () => { setSearch(""); setPillar("All"); };
  return <LocalizedContent><AdminMediaFrame>
    <div className="flex min-w-0 flex-wrap items-center justify-between gap-2 rounded-xl bg-[#e0e8fc] p-4 text-heritage"><span className="flex items-center gap-2 text-xs font-semibold leading-6"><Icon name="gallery" className="h-5 w-5 shrink-0" />Active: Media Library</span><span className={mediaMeta}>Sylhet Pilot</span></div>
    <p className="rounded-xl border border-[#e5e8ee] bg-white p-4 text-xs leading-6 text-[#414844]">Local prototype media. Viewing a photograph does not verify its associated heritage record.</p>
    <section aria-labelledby="media-library-title" className="overflow-hidden rounded-xl border-b-4 border-terracotta bg-heritage p-5 text-white">
      <h1 id="media-library-title" className="font-serif text-2xl font-semibold leading-8">Media Library</h1>
      <p lang="bn" className="mt-1 font-bangla text-base leading-7 text-white/90">মিডিয়া লাইব্রেরি</p>
      <p className="mt-3 text-xs leading-6 text-white/90">Browse photographs used across the Sylhet pilot.</p>
    </section>
    <div className="space-y-3">
      <label htmlFor="media-search" className="sr-only">Search photograph or heritage subject</label>
      <div className="flex min-w-0 items-center gap-2 rounded-xl border border-[#d9e2ed] bg-white px-3"><Icon name="search" className="h-5 w-5 shrink-0 text-heritage" /><input id="media-search" type="search" value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search photograph or heritage subject" className={`min-h-12 w-full min-w-0 bg-transparent py-3 text-xs leading-6 text-ink placeholder:text-[#59615c] ${adminFocus}`} /></div>
      <div role="group" aria-label="Media pillar filter" className="flex flex-wrap gap-2">
        {(["All", "Places", "Food", "Culture"] as const).map((value) => <button key={value} type="button" aria-pressed={pillar === value} onClick={() => setPillar(value)} className={`flex min-h-12 min-w-12 items-center justify-center gap-1.5 rounded-lg px-3 py-2 font-semibold ${pillar === value ? "bg-heritage text-white" : "bg-[#e0e8fc] text-heritage"} ${adminFocus}`}>{value !== "All" && <Icon name={recordPillarIcons[value]} className="h-4 w-4 shrink-0" />}<span>{value}</span></button>)}
      </div>
    </div>
    <section aria-labelledby="media-results-title" className="space-y-4">
      <div className="flex min-w-0 flex-wrap items-center justify-between gap-2"><div className="min-w-0"><h2 id="media-results-title" className={mediaHeading}>Photograph Register</h2><p role="status" aria-label="Media results" aria-live="polite" aria-atomic="true" className={`mt-1 ${mediaMeta}`}>{records.length} of {adminMediaRecords.length} photographs</p></div><button type="button" onClick={clear} className={`min-h-12 rounded-lg px-2 py-2 font-semibold text-[#a23e18] underline underline-offset-4 ${adminFocus}`}>Clear Filters</button></div>
      {records.length === 0 ? <div className="rounded-xl border border-[#e5e8ee] bg-white p-5 text-center"><h3 className={mediaHeading}>No photographs found</h3><p className="mt-2 text-xs leading-6 text-[#414844]">Try another subject or clear the filters.</p></div> : <div data-media-gallery className="space-y-4">
        {records.map((record) => <article key={record.key} data-media-key={record.key} aria-labelledby={`media-${record.key}`} className="overflow-hidden rounded-xl border border-[#e5e8ee] bg-white shadow-[0_2px_6px_rgba(27,67,50,0.03)]">
          <div className="p-2"><div className="relative h-[250px] overflow-hidden rounded-lg bg-[#eef2ff]"><Image src={record.image.src} alt={record.image.alt} fill sizes="(max-width: 640px) 94vw, 580px" unoptimized className="object-contain p-2" /><div className="absolute left-2 top-2 flex max-w-[calc(100%_-_1rem)] flex-wrap gap-1.5"><RecordPillarBadge pillar={record.pillar} />{record.evidenceOnly && <span className="rounded bg-white px-2 py-1 text-[11px] leading-5 text-heritage">Field Evidence</span>}</div></div></div>
          <div className="space-y-3 px-4 pb-4"><h3 id={`media-${record.key}`} className={mediaHeading}>{record.subject}</h3><p className="text-xs leading-6 text-[#414844]">{record.image.alt}</p><Link href={mediaDetailHref(record.key)} aria-label={`View Media Details: ${record.subject}`} className={`flex min-h-12 items-center justify-center gap-2 rounded-lg bg-[#a23e18] px-3 py-2 text-center text-xs font-semibold leading-6 text-white ${adminFocus}`}><Icon name="eye" className="h-4 w-4 shrink-0" /><span>View Media Details</span></Link></div>
        </article>)}
      </div>}
    </section>
  </AdminMediaFrame></LocalizedContent>;
}
