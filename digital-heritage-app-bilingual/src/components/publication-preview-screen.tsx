"use client";

import { LocalizedContent, Literal } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState, useSyncExternalStore } from "react";
import { Icon } from "@/components/icon";
import { AdminPublicationFrame } from "@/components/admin-publication-ui";
import { ContentStatusBadge, RecordPillarBadge } from "@/components/admin-records-ui";
import type { AdminHeritageRecord } from "@/lib/admin-heritage-records";
import { mediaFocus as focus, mediaHeading as heading, mediaMeta as meta, mediaPanel as panel } from "@/lib/admin-media-styles";
import { createPublicationPreview, publicationPreviewError, publicationVisibilityOptions, type PublicationPreview, type PublicationVisibility } from "@/lib/publication-preview";

const subscribe = () => () => {};
const clientReady = () => true;
const serverReady = () => false;
function focusBelowHeader(element: HTMLElement | null) {
  if (!element) return;
  element.focus({ preventScroll: true });
  const headerHeight = document.querySelector("[data-admin-publication-screen] header")?.getBoundingClientRect().height ?? 120;
  window.scrollTo({ top: Math.max(0, element.getBoundingClientRect().top + window.scrollY - headerHeight - 16), behavior: "instant" });
}
export function PublicationPreviewScreen({ record }: { record: AdminHeritageRecord }) {
  const ready = useSyncExternalStore(subscribe, clientReady, serverReady);
  const [visibility, setVisibility] = useState<PublicationVisibility | null>(null);
  const [notes, setNotes] = useState("");
  const [error, setError] = useState("");
  const [preview, setPreview] = useState<PublicationPreview | null>(null);
  const [completed, setCompleted] = useState(false);
  const notesRef = useRef<HTMLTextAreaElement>(null);
  const firstOptionRef = useRef<HTMLInputElement>(null);
  const summaryRef = useRef<HTMLHeadingElement>(null);
  const editingRef = useRef(false);
  useEffect(() => {
    if (preview) focusBelowHeader(summaryRef.current);
    else if (editingRef.current) { editingRef.current = false; focusBelowHeader(notesRef.current); }
  }, [preview, completed]);
  const openPreview = () => {
    const message = publicationPreviewError(visibility);
    setError(message);
    if (message) { focusBelowHeader(firstOptionRef.current); return; }
    setCompleted(false);
    setPreview(createPublicationPreview(record.id, visibility!, notes));
  };
  const editPreview = () => { editingRef.current = true; setCompleted(false); setPreview(null); };
  return <LocalizedContent><AdminPublicationFrame>
    <Link href="/admin/status" className={`inline-flex min-h-12 items-center gap-2 rounded-lg text-xs font-semibold leading-6 text-[#a23e18] ${focus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" /><span>Back to Status Manager</span></Link>
    <div><h1 className="font-serif text-2xl font-semibold leading-8 text-heritage-deep">Publication Preview</h1><p lang="bn" className="mt-1 font-bangla text-base leading-7 text-[#414844]">প্রকাশনা প্রিভিউ</p></div>
    <p className="flex items-start gap-2 rounded-xl bg-[#e0e8fc] p-4 text-xs leading-6 text-[#414844]"><Icon name="shield" className="mt-1 h-4 w-4 shrink-0 text-[#a23e18]" /><span>Local preview only — no visibility changes will be saved or published.</span></p>
    <section aria-labelledby="publication-record-title" className={`${panel} space-y-3`}>
      <div className="relative h-56 overflow-hidden rounded-lg bg-[#e0e8fc] sm:h-72"><Image fill unoptimized sizes="(max-width: 639px) 100vw, 548px" src={record.image.src} alt={record.image.alt} className={`h-full w-full ${record.imageFit === "contain" ? "object-contain" : "object-cover"}`} /><div className="absolute right-3 top-3"><RecordPillarBadge pillar={record.pillar} /></div></div>
      <div className="space-y-1"><h2 id="publication-record-title" className={heading}>{record.fields.title}</h2>{record.fields.titleBangla && <p lang="bn" className="font-bangla text-base leading-7 text-[#a23e18]">{record.fields.titleBangla}</p>}<p className="flex items-start gap-1.5 text-xs leading-6 text-[#414844]"><Icon name="location" className="mt-1 h-4 w-4 shrink-0 text-[#a23e18]" /><span>{record.location}</span></p></div>
      <p className="rounded-lg bg-[#eef2ff] p-3 font-mono text-[10px] leading-6 text-[#414844]">Local pilot record — no official registry designation, publication state or reviewer permissions are established by this preview.</p>
    </section>
    <section aria-label="Current record status" className="space-y-3 rounded-xl bg-[#eef2ff] p-4">
      <div className="space-y-2"><p className="text-xs leading-6 text-[#414844]">Current content status</p><ContentStatusBadge status={record.status} /><p className="font-mono text-[10px] leading-6 text-[#414844]">Publication workflow: Not connected</p></div>
      <p className="text-xs leading-6 text-[#414844]">Source review does not establish official verification. Contribution approval, verification and publication are separate decisions.</p>
    </section>
    {!preview ? <>
      <fieldset disabled={!ready} aria-describedby={`publication-visibility-note publication-access-note${error ? " publication-visibility-error" : ""}`} className="min-w-0 space-y-3">
        <legend className={heading}>Proposed publication visibility</legend><p id="publication-visibility-note" className="text-xs leading-6 text-[#414844]">Select a publication visibility level for this local preview. No option is selected initially.</p>
        {publicationVisibilityOptions.map((option, index) => <label key={option.value} className={`flex min-h-12 cursor-pointer items-start gap-3 rounded-xl border p-4 ${visibility === option.value ? "border-[#a23e18] bg-[#fff2ec]" : "border-[#e5e8ee] bg-white"}`}><input ref={index === 0 ? firstOptionRef : undefined} type="radio" name="publication-visibility" value={option.value} checked={visibility === option.value} onChange={() => { setVisibility(option.value); setError(""); }} aria-label={option.value} className={`mt-1 h-5 w-5 shrink-0 accent-[#a23e18] ${focus}`} /><span className="min-w-0"><span className="block text-sm font-semibold leading-6 text-heritage">{option.value}</span><span className="mt-1 block text-xs leading-6 text-[#414844]">{option.description}</span></span></label>)}
        <p id="publication-access-note" className="font-mono text-[10px] leading-6 text-[#414844]">Choosing an option does not configure real access permissions or server rules.</p>
        {error && <p id="publication-visibility-error" role="alert" className="rounded-lg bg-[#ffdad6] p-3 text-xs leading-6 text-[#93000a]">{error}</p>}
      </fieldset>
      <section aria-labelledby="publication-notes-title" className="space-y-2"><h2 id="publication-notes-title" className="text-sm font-semibold leading-6 text-heritage"><label htmlFor="publication-notes">Publication notes (optional)</label></h2><textarea ref={notesRef} id="publication-notes" disabled={!ready} value={notes} onChange={(event) => setNotes(event.target.value)} aria-describedby="publication-notes-note" placeholder="Add context, restrictions or pilot remarks…" rows={3} className={`min-h-28 w-full min-w-0 resize-y rounded-xl border border-[#e5e8ee] bg-white p-4 text-sm leading-6 text-ink ${focus}`} /><p id="publication-notes-note" className="text-xs leading-6 text-[#414844]">Notes stay in memory and are discarded when you leave or reload.</p></section>
      <section aria-labelledby="publication-guidance-title" className="space-y-2 rounded-xl bg-[#ffede5] p-4"><h2 id="publication-guidance-title" className="flex items-start gap-2 text-sm font-semibold leading-6 text-[#822801]"><Icon name="shield" className="mt-1 h-4 w-4 shrink-0" /><span>Responsible Publication Guidance</span></h2><p className="text-xs leading-6 text-[#414844]">Consider community consent, private residences, sensitive locations and media permission before public release.</p><p className="font-mono text-[10px] leading-6 text-[#822801]">Prototype-only media must be licensed or replaced before public production release.</p></section>
      {!ready && <p className="rounded-lg bg-[#ffdad6] p-3 text-xs leading-6 text-[#93000a]">JavaScript is needed for the local preview. No publication decision can be submitted from this page.</p>}
      <div data-publication-actions className="sticky bottom-0 z-20 rounded-xl border border-[#e5e8ee] bg-parchment/95 p-3 pb-[max(.75rem,env(safe-area-inset-bottom))] backdrop-blur-md"><button type="button" disabled={!ready} onClick={openPreview} className={`flex min-h-12 w-full min-w-0 items-start justify-center gap-2 rounded-lg bg-[#a23e18] px-3 py-3 text-center text-xs font-semibold leading-6 text-white disabled:cursor-not-allowed disabled:opacity-60 ${focus}`}><Icon name="eye" className="mt-1 h-4 w-4 shrink-0" /><span>Preview Visibility Change</span></button></div>
    </> : <section aria-labelledby="publication-summary-title" className="space-y-4 rounded-xl bg-[#eef2ff] p-4">
      <div className="space-y-1"><h2 ref={summaryRef} tabIndex={-1} id="publication-summary-title" className={`${heading} outline-none`}>{completed ? "Local preview completed." : "Visibility Preview Summary"}</h2><p className="text-xs leading-6 text-[#414844]">{completed ? "No publication settings, record status or access permissions were changed." : "Review the proposed visibility for this local preview only."}</p></div>
      <dl className="space-y-3 rounded-xl bg-white p-4">{[["Record", record.fields.title], ["Current Content Status (Unchanged)", record.status], ["Publication Workflow (Unchanged)", "Not connected"], ["Proposed Visibility", preview.visibility], ["Entered Notes", preview.notes || "No notes entered."]].map(([label, value]) => <div key={label} className="min-w-0"><dt className={meta}>{label}</dt><dd className="mt-1 whitespace-pre-wrap text-sm leading-7 text-ink">{label === "Entered Notes" ? <Literal fallback="No notes entered.">{preview.notes}</Literal> : value}</dd></div>)}</dl>
      <p className={`rounded-lg p-3 text-xs leading-6 ${completed ? "bg-heritage text-white" : "bg-[#e0e8fc] text-[#414844]"}`}>Nothing was saved, published or sent to a server. Existing records and public pages remain unchanged.</p>
      <div className="flex min-w-0 flex-col gap-2 sm:flex-row"><button type="button" onClick={editPreview} className={`min-h-12 min-w-0 flex-1 rounded-lg bg-[#e0e8fc] px-3 py-3 text-xs font-semibold leading-6 text-heritage ${focus}`}>Edit Preview</button>{!completed ? <button type="button" onClick={() => setCompleted(true)} className={`min-h-12 min-w-0 flex-1 rounded-lg bg-heritage px-3 py-3 text-xs font-semibold leading-6 text-white ${focus}`}>Confirm Local Preview</button> : <Link href="/admin/status" className={`flex min-h-12 min-w-0 flex-1 items-center justify-center rounded-lg bg-heritage px-3 py-3 text-center text-xs font-semibold leading-6 text-white ${focus}`}>Return to Status Manager</Link>}</div>
    </section>}
  </AdminPublicationFrame></LocalizedContent>;
}
export function UnknownPublicationScreen() {
  return <LocalizedContent><AdminPublicationFrame><section className={panel}><h1 className={heading}>Pilot record not available</h1><p className="mt-3 text-xs leading-6 text-[#414844]">This record is not part of the local publication preview. No live publication workflow is connected.</p><Link href="/admin/status" className={`mt-4 inline-flex min-h-12 items-center gap-2 rounded-lg text-xs font-semibold leading-6 text-heritage ${focus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" /><span>Back to Status Manager</span></Link></section></AdminPublicationFrame></LocalizedContent>;
}
