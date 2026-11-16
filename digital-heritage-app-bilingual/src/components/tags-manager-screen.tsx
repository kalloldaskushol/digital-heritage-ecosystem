"use client";

import { LocalizedContent } from '@/components/language-provider';
import Link from "next/link";
import { useState } from "react";
import { Icon } from "@/components/icon";
import { AdminTagsFrame, IllustrativeTagBadge, useTagPreviewReady } from "@/components/admin-tags-ui";
import { RecordPillarBadge } from "@/components/admin-records-ui";
import { NewTagPreviewSheet } from "@/components/new-tag-preview-sheet";
import { mediaFocus as focus, mediaHeading as heading, mediaMeta as meta, mediaPanel as panel } from "@/lib/admin-media-styles";
import { filterTagExamples, initialTagFilters, tagExamples, tagHref, tagPillars, type TagFilters } from "@/lib/tag-preview";

export function TagsManagerScreen() {
  const ready = useTagPreviewReady();
  const [filters, setFilters] = useState<TagFilters>({ ...initialTagFilters });
  const [sheetOpen, setSheetOpen] = useState(false);
  const tags = filterTagExamples(filters);
  return <LocalizedContent><AdminTagsFrame>
    <section aria-labelledby="tags-title" className="space-y-2"><div className="flex min-w-0 flex-wrap items-start gap-x-3 gap-y-1"><h1 id="tags-title" className="font-serif text-2xl font-semibold leading-8 text-heritage-deep">Tags Manager</h1><p lang="bn" className="font-bangla text-base leading-7 text-[#a23e18]">ট্যাগ ব্যবস্থাপনা</p></div><p className="text-xs leading-6 text-[#414844]">Explore example tags for organizing Food, Places and Culture.</p></section>
    <section aria-labelledby="tags-disconnected-title" className="flex items-start gap-2 rounded-xl bg-[#eef2ff] p-4"><Icon name="shield" className="mt-1 h-5 w-5 shrink-0 text-[#a23e18]" /><div className="min-w-0"><h2 id="tags-disconnected-title" className="text-sm font-semibold leading-6 text-ink">Tag management not connected.</h2><p className="mt-1 text-xs leading-6 text-[#414844]">Tags and record associations shown here are illustrative examples.</p></div></section>
    <section aria-label="Example tag search and filters" className={`${panel} space-y-3`}><label htmlFor="tag-search" className="sr-only">Search example tags</label><div className="flex min-w-0 items-center gap-2 rounded-lg bg-parchment px-3"><Icon name="search" className="h-5 w-5 shrink-0 text-[#59615c]" /><input id="tag-search" type="search" autoComplete="off" value={filters.search} onChange={(event) => setFilters((current) => ({ ...current, search: event.target.value }))} placeholder="Search example tags…" className={`min-h-12 w-full min-w-0 bg-transparent py-3 text-sm leading-6 text-ink ${focus}`} /></div><div role="group" aria-label="Tag pillar filter" className="flex min-w-0 flex-wrap gap-1.5">{(["All", ...tagPillars] as const).map((pillar) => <button key={pillar} type="button" aria-pressed={filters.pillar === pillar} onClick={() => setFilters((current) => ({ ...current, pillar }))} className={`min-h-12 max-w-full rounded-lg px-3 py-3 text-xs font-semibold leading-6 ${filters.pillar === pillar ? "bg-heritage text-white" : "bg-[#e0e8fc] text-heritage"} ${focus}`}>{pillar === "All" ? "All Pillars" : pillar}</button>)}</div><button type="button" onClick={() => setFilters({ ...initialTagFilters })} className={`min-h-12 rounded-lg px-2 py-2 text-xs leading-6 text-[#a23e18] underline underline-offset-4 ${focus}`}>Clear Filters</button></section>
    <section aria-labelledby="tag-examples-title" className="space-y-4"><div><div className="flex min-w-0 flex-wrap items-baseline justify-between gap-2"><h2 id="tag-examples-title" className={heading}>Example Tags</h2><p role="status" aria-label="Example tag results" aria-live="polite" aria-atomic="true" className={meta}>{tags.length} of {tagExamples.length} local tag examples</p></div><p className="mt-1 text-xs leading-6 text-[#414844]">Example labels, not an official taxonomy or saved assignments.</p></div>
      {!tags.length ? <div className={`${panel} text-center`}><h3 className={heading}>No matching example tags.</h3><p className="mt-2 text-xs leading-6 text-[#414844]">Try another search or clear the filters.</p></div> : tags.map((tag) => <article key={tag.id} aria-label={tag.fields.name} data-tag-example={tag.id} className={`${panel} space-y-3`}><div className="flex min-w-0 flex-wrap items-start gap-2"><RecordPillarBadge pillar={tag.pillar} /><IllustrativeTagBadge /></div><h3 className={heading}>{tag.fields.name}</h3><p className="text-sm leading-7 text-[#414844]">{tag.fields.description}</p><Link href={tagHref(tag.id)} aria-label={`Open Tag Preview: ${tag.fields.name}`} className={`flex min-h-12 w-full min-w-0 items-start justify-center gap-2 rounded-lg bg-heritage px-3 py-3 text-center text-xs font-semibold leading-6 text-white ${focus}`}><Icon name="eye" className="mt-1 h-4 w-4 shrink-0" /><span>Open Tag Preview</span></Link></article>)}
    </section>
    <button type="button" disabled={!ready} onClick={() => setSheetOpen(true)} className={`flex min-h-12 w-full min-w-0 items-start justify-center gap-2 rounded-lg bg-[#a23e18] px-3 py-3 text-center text-xs font-semibold leading-6 text-white disabled:cursor-not-allowed disabled:opacity-60 ${focus}`}><Icon name="plus" className="mt-1 h-4 w-4 shrink-0" /><span>Preview New Tag</span></button>
    {!ready && <p className="rounded-lg bg-[#ffdad6] p-3 text-xs leading-6 text-[#93000a]">JavaScript is needed for local tag previews. No tag can be created from this page.</p>}
    {sheetOpen && <NewTagPreviewSheet onClose={() => setSheetOpen(false)} />}
  </AdminTagsFrame></LocalizedContent>;
}
