"use client";

import { LocalizedContent, Literal } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState, useSyncExternalStore } from "react";
import { Icon } from "@/components/icon";
import { AdminVerificationFrame } from "@/components/admin-verification-ui";
import { ContentStatusBadge, RecordPillarBadge } from "@/components/admin-records-ui";
import { editRecordHref, type AdminHeritageRecord } from "@/lib/admin-heritage-records";
import { mediaFocus as focus, mediaHeading as heading, mediaMeta as meta, mediaPanel as panel } from "@/lib/admin-media-styles";
import { createVerificationPreview, verificationChecklist, verificationOutcomes, verificationPreviewError, type VerificationOutcome, type VerificationPreview } from "@/lib/verification-preview";

const subscribe = () => () => {};
const clientReady = () => true;
const serverReady = () => false;
function focusBelowHeader(element: HTMLElement | null) {
  if (!element) return;
  element.focus({ preventScroll: true });
  const headerHeight = document.querySelector("[data-admin-verification-screen] header")?.getBoundingClientRect().height ?? 120;
  window.scrollTo({ top: Math.max(0, element.getBoundingClientRect().top + window.scrollY - headerHeight - 16), behavior: "instant" });
}
export function VerificationDetailScreen({ record }: { record: AdminHeritageRecord }) {
  const ready = useSyncExternalStore(subscribe, clientReady, serverReady);
  const [checks, setChecks] = useState<boolean[]>(verificationChecklist.map(() => false));
  const [notes, setNotes] = useState("");
  const [outcome, setOutcome] = useState<VerificationOutcome | null>(null);
  const [error, setError] = useState("");
  const [preview, setPreview] = useState<VerificationPreview | null>(null);
  const [completed, setCompleted] = useState(false);
  const [feedback, setFeedback] = useState("");
  const notesRef = useRef<HTMLTextAreaElement>(null);
  const firstOutcomeRef = useRef<HTMLInputElement>(null);
  const summaryRef = useRef<HTMLHeadingElement>(null);
  const feedbackRef = useRef<HTMLParagraphElement>(null);
  const editingRef = useRef(false);
  useEffect(() => {
    if (preview) focusBelowHeader(summaryRef.current);
    else if (editingRef.current) { editingRef.current = false; focusBelowHeader(notesRef.current); }
  }, [preview, completed]);
  useEffect(() => { if (feedback) focusBelowHeader(feedbackRef.current); }, [feedback]);
  const openPreview = () => {
    const message = verificationPreviewError(outcome);
    setError(message);
    if (message) { focusBelowHeader(firstOutcomeRef.current); return; }
    setCompleted(false);
    setPreview(createVerificationPreview(record.id, outcome!, checks, notes));
  };
  const editPreview = () => { editingRef.current = true; setCompleted(false); setPreview(null); };
  return <LocalizedContent><AdminVerificationFrame>
    <Link href="/admin/verification" className={`inline-flex min-h-12 items-center gap-2 rounded-lg text-xs font-semibold leading-6 text-[#a23e18] ${focus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" /><span>Back to Verification Manager</span></Link>
    <div><h1 className="font-serif text-2xl font-semibold leading-8 text-heritage-deep">Verification Detail Preview</h1><p lang="bn" className="mt-1 font-bangla text-base leading-7 text-[#a23e18]">যাচাইয়ের প্রিভিউ</p></div>
    <p className="flex items-start gap-2 rounded-xl bg-[#e0e8fc] p-4 text-xs leading-6 text-[#414844]"><Icon name="shield" className="mt-1 h-4 w-4 shrink-0 text-heritage" /><span>This preview does not officially verify or publish a record.</span></p>
<section aria-labelledby="verification-record-title" className="min-w-0 overflow-hidden rounded-xl border border-[#e5e8ee] bg-white shadow-[0_2px_6px_rgba(27,67,50,0.03)]"><div className="relative h-56 bg-[#e0e8fc] sm:h-72"><Image fill unoptimized sizes="(max-width: 639px) 100vw, 580px" src={record.image.src} alt={record.image.alt} className={`h-full w-full ${record.imageFit === "contain" ? "object-contain" : "object-cover"}`} /></div><div className="space-y-2 p-4"><div className="flex min-w-0 flex-wrap items-start gap-2"><RecordPillarBadge pillar={record.pillar} /><ContentStatusBadge status={record.status} /></div><h2 id="verification-record-title" className={heading}>{record.fields.title}</h2>{record.fields.titleBangla && <p lang="bn" className="font-bangla text-base leading-7 text-[#414844]">{record.fields.titleBangla}</p>}<p className="flex items-start gap-1.5 text-xs leading-6 text-[#414844]"><Icon name="location" className="mt-1 h-4 w-4 shrink-0 text-[#a23e18]" /><span>{record.location}</span></p></div></section>
    <section aria-labelledby="verification-support-title" className="space-y-3"><h2 id="verification-support-title" className={heading}>Supporting Information</h2>
      {[{ title: "Existing Record Description", icon: "book-open" as const, copy: record.fields.description }, { title: "Existing Record Photograph", icon: "gallery" as const, copy: "The photograph shown above is the existing local pilot image. It does not establish verification." }, { title: "Supporting References", icon: "book-open" as const, copy: record.href ? "Supporting information is available through the heritage dossier. Source review remains separate from official verification." : "A public heritage dossier is not available for this pilot record yet." }, { title: "Local Verification Note", icon: "check" as const, copy: "Further local evidence may still be required." }].map((item) => <article key={item.title} className="rounded-xl bg-[#eef2ff] p-4"><h3 className="flex items-start gap-2 text-sm font-semibold leading-6 text-heritage"><Icon name={item.icon} className="mt-1 h-4 w-4 shrink-0" /><span>{item.title}</span></h3><p className="mt-1 text-xs leading-6 text-[#414844]">{item.copy}</p></article>)}
      <div className="space-y-2">{record.href ? <Link href={record.href} className={`flex min-h-12 items-start gap-2 rounded-lg bg-white px-4 py-3 text-xs font-semibold leading-6 text-heritage ${focus}`}><Icon name="building" className="mt-1 h-4 w-4 shrink-0" /><span>Open Heritage Record</span></Link> : <button type="button" onClick={() => setFeedback(`${record.fields.title} detail will be available in a later build step. No record was changed.`)} className={`flex min-h-12 w-full items-start gap-2 rounded-lg bg-white px-4 py-3 text-left text-xs font-semibold leading-6 text-heritage ${focus}`}><Icon name="building" className="mt-1 h-4 w-4 shrink-0" /><span>Open Heritage Record</span></button>}<Link href={editRecordHref(record.id)} className={`flex min-h-12 items-start gap-2 rounded-lg bg-white px-4 py-3 text-xs font-semibold leading-6 text-heritage ${focus}`}><Icon name="edit" className="mt-1 h-4 w-4 shrink-0" /><span>Open Record Edit Preview</span></Link></div>
      <p ref={feedbackRef} tabIndex={-1} role="status" aria-label="Record destination feedback" aria-live="polite" className={feedback ? "rounded-lg bg-[#e0e8fc] p-3 text-xs leading-6 text-heritage outline-none" : "sr-only"}>{feedback}</p>
    </section>
    {!preview ? <>
      <section aria-labelledby="verification-checklist-title" className="space-y-3"><h2 id="verification-checklist-title" className={heading}>Review Checklist</h2><p id="verification-checklist-note" className="text-xs leading-6 text-[#414844]">Checklist selections are for this local preview only.</p><fieldset aria-describedby="verification-checklist-note" disabled={!ready} className="min-w-0 space-y-2"><legend className="sr-only">Verification review considerations</legend>{verificationChecklist.map((text, index) => <label key={text} className="flex min-h-12 cursor-pointer items-start gap-3 rounded-xl bg-white p-4 text-sm leading-6 text-ink"><input type="checkbox" checked={checks[index]} onChange={(event) => setChecks((current) => current.map((checked, checkIndex) => checkIndex === index ? event.target.checked : checked))} className={`mt-1 h-5 w-5 shrink-0 accent-[#1b4332] ${focus}`} /><span className="min-w-0">{text}</span></label>)}</fieldset></section>
      <section aria-labelledby="verification-notes-title" className="space-y-3"><h2 id="verification-notes-title" className={heading}><label htmlFor="verification-notes">Review Notes</label></h2><textarea ref={notesRef} id="verification-notes" disabled={!ready} value={notes} onChange={(event) => setNotes(event.target.value)} aria-describedby="verification-notes-note" placeholder="Explain your review or identify information still needed." rows={5} className={`min-h-36 w-full min-w-0 resize-y rounded-xl border border-[#e5e8ee] bg-white p-4 text-sm leading-6 text-ink ${focus}`} /><p id="verification-notes-note" className="text-xs leading-6 text-[#414844]">Optional notes remain in memory and are discarded when you leave or reload.</p></section>
      <p className="flex items-start gap-2 rounded-xl bg-[#ffdbcf] p-4 text-xs font-semibold leading-6 text-[#822801]"><Icon name="shield" className="mt-1 h-5 w-5 shrink-0" /><span>Contribution approval, verification and publication are separate decisions.</span></p>
<section aria-labelledby="verification-outcome-title" className="space-y-3"><h2 id="verification-outcome-title" className={heading}>Proposed Review Outcome</h2><p id="verification-outcome-note" className="text-xs leading-6 text-[#414844]">Proposed review outcomes, not changes to the record’s current status.</p><fieldset disabled={!ready} aria-describedby={`verification-outcome-note${error ? " verification-outcome-error" : ""}`} className="min-w-0 space-y-2"><legend className="sr-only">Proposed review outcome</legend>{verificationOutcomes.map((value, index) => <label key={value} className={`flex min-h-12 cursor-pointer items-start gap-3 rounded-xl border p-4 text-sm font-semibold leading-6 ${outcome === value ? "border-[#a23e18] bg-[#fff2ec] text-[#822801]" : "border-[#e5e8ee] bg-white text-ink"}`}><input ref={index === 0 ? firstOutcomeRef : undefined} type="radio" name="verification-outcome" value={value} checked={outcome === value} onChange={() => { setOutcome(value); setError(""); }} className={`mt-1 h-5 w-5 shrink-0 accent-[#a23e18] ${focus}`} /><span className="min-w-0">{value}</span></label>)}</fieldset>{error && <p id="verification-outcome-error" role="alert" className="rounded-lg bg-[#ffdad6] p-3 text-xs leading-6 text-[#93000a]">{error}</p>}</section>
      {!ready && <p className="rounded-lg bg-[#ffdad6] p-3 text-xs leading-6 text-[#93000a]">JavaScript is needed for the local preview. No verification decision can be submitted from this page.</p>}
      <div data-verification-actions className="sticky bottom-0 z-20 rounded-xl border border-[#e5e8ee] bg-parchment/95 p-3 pb-[max(.75rem,env(safe-area-inset-bottom))] backdrop-blur-md"><button type="button" disabled={!ready} onClick={openPreview} className={`flex min-h-12 w-full min-w-0 items-start justify-center gap-2 rounded-lg bg-[#a23e18] px-3 py-3 text-center text-xs font-semibold leading-6 text-white disabled:cursor-not-allowed disabled:opacity-60 ${focus}`}><Icon name="eye" className="mt-1 h-4 w-4 shrink-0" /><span>Preview Review Outcome</span></button></div>
    </> : <section aria-labelledby="verification-summary-title" className={`${panel} space-y-4`}>
      <div className="flex min-w-0 flex-wrap items-start justify-between gap-2"><h2 ref={summaryRef} tabIndex={-1} id="verification-summary-title" className={`${heading} outline-none`}>{completed ? "Local preview completed." : "Outcome Preview Summary"}</h2><span className={`rounded bg-[#e0e8fc] px-2 py-1 ${meta}`}>Preview only</span></div>
      <dl className="space-y-3 rounded-lg bg-[#eef2ff] p-4">{[["Record", record.fields.title], ["Selected Outcome", preview.outcome], ["Current Content Status (Unchanged)", record.status], ["Checklist Selections", `${preview.checks.filter(Boolean).length} of ${verificationChecklist.length} selected in this preview`], ["Entered Notes", preview.notes || "No notes entered."]].map(([label, value]) => <div key={label} className="min-w-0"><dt className={meta}>{label}</dt><dd className="mt-1 whitespace-pre-wrap text-sm leading-7 text-ink">{label === "Entered Notes" ? <Literal fallback="No notes entered.">{preview.notes}</Literal> : value}</dd></div>)}</dl>
      <ul aria-label="Preview checklist selections" className="space-y-2">{verificationChecklist.map((text, index) => <li key={text} className="flex items-start gap-2 text-xs leading-6 text-[#414844]"><Icon name={preview.checks[index] ? "check" : "x"} className="mt-1 h-4 w-4 shrink-0 text-heritage" /><span><span className="sr-only">{preview.checks[index] ? "Selected: " : "Not selected: "}</span>{text}</span></li>)}</ul>
      <p className="rounded-lg bg-[#e0e8fc] p-3 text-xs leading-6 text-[#414844]">{completed ? "Nothing was saved, published or sent to a server. The record’s status is unchanged." : "This is a local review outcome preview. Confirming does not verify, publish or change the record."}</p>
      <div className="flex min-w-0 flex-col gap-2 sm:flex-row"><button type="button" onClick={editPreview} className={`min-h-12 min-w-0 flex-1 rounded-lg bg-[#e0e8fc] px-3 py-3 text-xs font-semibold leading-6 text-heritage ${focus}`}>Edit Preview</button>{!completed ? <button type="button" onClick={() => setCompleted(true)} className={`min-h-12 min-w-0 flex-1 rounded-lg bg-heritage px-3 py-3 text-xs font-semibold leading-6 text-white ${focus}`}>Confirm Local Preview</button> : <Link href="/admin/verification" className={`flex min-h-12 min-w-0 flex-1 items-center justify-center rounded-lg bg-heritage px-3 py-3 text-center text-xs font-semibold leading-6 text-white ${focus}`}>Return to Verification Manager</Link>}</div>
    </section>}
  </AdminVerificationFrame></LocalizedContent>;
}
export function UnknownVerificationScreen() {
  return <LocalizedContent><AdminVerificationFrame><section className={panel}><h1 className={heading}>Pilot record not available</h1><p className="mt-3 text-xs leading-6 text-[#414844]">This record is not part of the local verification preview. No live verification service is connected.</p><Link href="/admin/verification" className={`mt-4 inline-flex min-h-12 items-center gap-2 rounded-lg text-xs font-semibold leading-6 text-heritage ${focus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" /><span>Back to Verification Manager</span></Link></section></AdminVerificationFrame></LocalizedContent>;
}
