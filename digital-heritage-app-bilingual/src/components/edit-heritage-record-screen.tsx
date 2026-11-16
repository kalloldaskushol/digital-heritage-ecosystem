"use client";

import { LocalizedContent, Literal } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState, useSyncExternalStore, type FormEvent, type ReactNode } from "react";
import { adminFocus } from "@/components/admin-workspace-chrome";
import { AdminRecordsFrame, ContentStatusBadge, RecordPillarBadge, RecordPreviewDialog, recordsHeading, recordsMeta, recordsPanel } from "@/components/admin-records-ui";
import { Icon } from "@/components/icon";
import { editableFieldLabels, proposedRecordChanges, recordPreviewErrors, type AdminHeritageRecord, type EditableRecordFields, type RecordFieldChange } from "@/lib/admin-heritage-records";

const recordsHref = "/admin/heritage-records";
const subscribe = () => () => {};
const clientReady = () => true;
const serverReady = () => false;
type ChangesPreview = Readonly<{ changes: readonly RecordFieldChange[]; note: string }>;
function FormSection({ number, title, children }: { number: number; title: string; children: ReactNode }) {
  return <LocalizedContent><section aria-labelledby={`edit-section-${number}`} className={`${recordsPanel} space-y-4`}><h2 id={`edit-section-${number}`} className={recordsHeading}><span className="mr-2 inline-grid h-6 w-6 place-items-center rounded bg-heritage-deep align-middle font-mono text-[10px] leading-5 text-white">{number}</span>{title}</h2>{children}</section></LocalizedContent>;
}
function ChangesList({ changes }: { changes: readonly RecordFieldChange[] }) {
  return <LocalizedContent><div className="space-y-3">{changes.map((change) => <section key={change.field} aria-label={`Change: ${change.label}`} className="min-w-0 rounded-lg border border-[#e5e8ee] bg-white p-3"><h3 className="text-xs font-semibold leading-6 text-[#a23e18]">{change.label}</h3><dl className="mt-2 grid min-w-0 gap-3 sm:grid-cols-2"><div className="min-w-0 rounded-lg bg-[#eef2ff] p-3"><dt className={recordsMeta}>Current</dt><dd className="mt-1 whitespace-pre-wrap text-xs leading-6 text-[#414844]">{change.current || "Not provided"}</dd></div><div className="min-w-0 rounded-lg bg-[#e7f4ec] p-3"><dt className={recordsMeta}>Proposed</dt><dd className="mt-1 whitespace-pre-wrap text-xs leading-6 text-[#414844]"><Literal fallback="Not provided">{change.proposed}</Literal></dd></div></dl></section>)}</div></LocalizedContent>;
}
export function EditHeritageRecordScreen({ record }: { record: AdminHeritageRecord }) {
  // Server-rendered controls are disabled. No personal values have name attributes.
  // This preview never persists edits or calls an administrative API.
  const ready = useSyncExternalStore(subscribe, clientReady, serverReady);
  const [fields, setFields] = useState<EditableRecordFields>({ ...record.fields });
  const [note, setNote] = useState("");
  const [errors, setErrors] = useState<Partial<Record<keyof EditableRecordFields, string>>>({});
  const [feedback, setFeedback] = useState("");
  const [confirmation, setConfirmation] = useState<ChangesPreview | null>(null);
  const [result, setResult] = useState<ChangesPreview | null>(null);
  const resultRef = useRef<HTMLHeadingElement>(null);
  const controls = useRef<Partial<Record<keyof EditableRecordFields, HTMLInputElement | HTMLTextAreaElement>>>({});
  const changes = proposedRecordChanges(record.fields, fields);
  useEffect(() => { if (result) resultRef.current?.focus(); }, [result]);
  const update = (field: keyof EditableRecordFields, value: string) => {
    setFields((current) => ({ ...current, [field]: value }));
    setErrors((current) => { const next = { ...current }; delete next[field]; return next; });
    setFeedback("");
  };
  const preview = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    if (!ready) return;
    const validation = recordPreviewErrors(fields);
    setErrors(validation);
    const first = (Object.keys(validation) as (keyof EditableRecordFields)[])[0];
    if (first) {
      controls.current[first]?.focus({ preventScroll: true });
      requestAnimationFrame(() => { const top = controls.current[first]?.getBoundingClientRect().top; if (top !== undefined) window.scrollBy({ top: top - (document.querySelector("header")?.getBoundingClientRect().bottom ?? 0) - 16, behavior: "instant" }); });
      return;
    }
    if (!changes.length) { setFeedback("No field changes to preview. Edit a record field first."); return; }
    setFeedback(""); setConfirmation({ changes, note });
  };
  const confirm = () => { setResult(confirmation); setConfirmation(null); window.scrollTo({ top: 0, behavior: "instant" }); };
  const editAgain = () => { setResult(null); requestAnimationFrame(() => controls.current.title?.focus()); };
  const field = (key: keyof EditableRecordFields, multiline = false, rows = 3) => {
    const error = errors[key];
    const properties = {
      id: `record-field-${key}`, value: fields[key], onChange: (event: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => update(key, event.target.value),
      "aria-required": key === "title" || key === "description", "aria-invalid": !!error, "aria-describedby": error ? `record-error-${key}` : undefined,
      className: `min-h-12 w-full min-w-0 rounded-lg border ${error ? "border-[#ba1a1a]" : "border-transparent"} bg-[#eef2ff] p-3 text-sm leading-6 text-ink ${key === "titleBangla" ? "font-bangla" : "font-sans"} ${adminFocus}`,
    };
    return <div className="min-w-0 space-y-1.5"><label htmlFor={properties.id} className="block text-xs font-semibold leading-6 text-heritage">{editableFieldLabels[key]}{properties["aria-required"] && <span aria-hidden="true" className="ml-1 text-[#a23e18]">*</span>}</label>{multiline ? <textarea {...properties} rows={rows} ref={(node) => { controls.current[key] = node ?? undefined; }} /> : <input {...properties} type="text" autoComplete="off" ref={(node) => { controls.current[key] = node ?? undefined; }} />}{error && <p id={`record-error-${key}`} role="alert" className="rounded-lg bg-[#ffdad6] p-2 text-xs leading-6 text-[#93000a]">{error}</p>}</div>;
  };
  const summary = <section aria-labelledby="edit-record-summary-title" className={`${recordsPanel} space-y-3 border-t-[3px] border-t-heritage-deep`}><p className={recordsMeta}>Current prototype record</p><h2 id="edit-record-summary-title" className={recordsHeading}>{record.fields.title}</h2>{record.fields.titleBangla && <p lang="bn" className="font-bangla text-sm leading-6 text-[#a23e18]">{record.fields.titleBangla}</p>}<RecordPillarBadge pillar={record.pillar} /><p className="flex items-start gap-1.5 text-xs leading-6 text-[#414844]"><Icon name="location" className="mt-1 h-4 w-4 shrink-0 text-[#a23e18]" /><span>{record.location}</span></p><ContentStatusBadge status={record.status} /><p className="text-xs leading-6 text-[#59615c]">Pillar, location and record status are read-only. Editing does not change verification or publication status.</p></section>;
  return <LocalizedContent><AdminRecordsFrame feedback={feedback} onFeedback={setFeedback} editing={!result}>
    <Link href={recordsHref} className={`inline-flex min-h-12 items-center gap-2 rounded-lg text-xs font-semibold leading-6 text-heritage ${adminFocus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" />Back to Heritage Records</Link>
    <section className={`${recordsPanel} border-t-[3px] border-t-[#a23e18]`}><h1 ref={result ? resultRef : undefined} tabIndex={result ? -1 : undefined} className="font-serif text-[24px] font-semibold leading-8 text-heritage-deep outline-none lg:text-[28px] lg:leading-9">{result ? "Changes Previewed" : "Edit Heritage Record Preview"}</h1><p lang="bn" className="mt-1 font-bangla text-base leading-7 text-[#a23e18]">{result ? "পরিবর্তনের পূর্বরূপ" : "ঐতিহ্য রেকর্ড সম্পাদনা"}</p><p className="mt-4 flex items-start gap-2.5 rounded-lg bg-[#e6edfc] p-3 text-xs leading-6 text-[#414844]"><Icon name="shield" className="mt-1 h-5 w-5 shrink-0 text-[#a23e18]" /><span>{result ? "No record was updated or published." : "Changes stay in this screen only. No record will be updated or published."}</span></p></section>
    <div className="grid min-w-0 items-start gap-4 lg:grid-cols-[minmax(0,2fr)_minmax(0,1fr)] lg:gap-5"><div className="min-w-0 lg:col-start-2 lg:row-start-1">{summary}</div><div className="min-w-0 space-y-4 lg:col-start-1 lg:row-start-1">
      {result ? <><section aria-labelledby="previewed-fields-title" className={`${recordsPanel} space-y-4`}><h2 id="previewed-fields-title" className={recordsHeading}>Proposed Changes</h2><p className="text-xs leading-6 text-[#414844]">{result.changes.length} field{result.changes.length === 1 ? "" : "s"} previewed in memory only. Reloading or leaving this screen discards the preview.</p><ChangesList changes={result.changes} /><div className="rounded-lg bg-[#eef2ff] p-3"><h3 className={recordsMeta}>Your Change Note</h3><p className="mt-2 whitespace-pre-wrap text-xs leading-6 text-[#414844]"><Literal fallback="No change note entered.">{result.note.trim() ? result.note : null}</Literal></p></div><p className="text-xs leading-6 text-[#a23e18]">No published record, media credit, saved draft, queue status or permission was changed.</p></section><div className="flex flex-col gap-2 sm:flex-row"><button type="button" onClick={editAgain} className={`min-h-12 rounded-lg bg-[#e0e8fc] px-4 py-3 text-xs font-semibold leading-6 text-heritage ${adminFocus}`}>Back to Editing</button><Link href={recordsHref} className={`inline-flex min-h-12 items-center justify-center rounded-lg bg-heritage px-4 py-3 text-xs font-semibold leading-6 text-white ${adminFocus}`}>Return to Heritage Records</Link></div></> : <form id="heritage-record-preview-form" aria-label="Local record editing preview" onSubmit={preview} noValidate><fieldset disabled={!ready} className="min-w-0 space-y-4"><legend className="sr-only">Proposed record changes, not a server update</legend>
        <FormSection number={1} title="Record Identity"><div className="grid min-w-0 gap-4 sm:grid-cols-2">{field("title")}{field("titleBangla")}</div><div className="space-y-1.5"><p className="text-xs font-semibold leading-6 text-heritage">Pillar Classification</p><div className="flex min-h-12 items-center justify-between gap-2 rounded-lg bg-[#e0e8fc] p-3"><RecordPillarBadge pillar={record.pillar} /><span className={recordsMeta}>Read-only</span></div></div></FormSection>
        <FormSection number={2} title="Location Data"><dl className="grid min-w-0 gap-3 sm:grid-cols-3">{[{ label: "District", value: record.district }, { label: "Upazila", value: record.upazila }, { label: "Locality", value: record.locality }].map((item) => <div key={item.label} className="min-w-0"><dt className="text-xs font-semibold leading-6 text-heritage">{item.label}</dt><dd className="mt-1 min-h-12 rounded-lg bg-[#e0e8fc] p-3 text-sm leading-6 text-[#414844]">{item.value || "Not supplied"}</dd></div>)}</dl><p className="text-xs leading-6 text-[#59615c]">Existing location values only, displayed read-only; no GPS or map.</p></FormSection>
        <FormSection number={3} title="Archival Description">{field("description", true)}{field("historicalContext", true, 5)}<p className="text-xs leading-6 text-[#59615c]">Existing prototype information; no definitive chronology is implied. Unprovided information starts blank.</p></FormSection>
        <FormSection number={4} title="Visitor Guidance"><div className="grid min-w-0 gap-4 sm:grid-cols-2">{field("visitingHours")}{field("conditions")}</div>{field("etiquette", true)}<p className="text-xs leading-6 text-[#59615c]">Retain permission and privacy guidance. Unconfirmed hours or conditions are not supplied automatically.</p></FormSection>
        <FormSection number={5} title="Existing Media"><div className="grid min-w-0 items-start gap-3 sm:grid-cols-[9rem_minmax(0,1fr)]"><div className="relative aspect-[4/3] min-w-0 overflow-hidden rounded-lg bg-[#e0e8fc]"><Image src={record.image.src} alt={record.image.alt} fill sizes="(min-width: 640px) 144px, 360px" className={record.imageFit === "contain" ? "object-contain" : "object-cover"} /></div><p className="rounded-lg bg-[#e6edfc] p-3 text-xs leading-6 text-[#414844]">Existing photograph retained. Media replacement is not included in this step. Alt-text edits are previewed only and do not change the media register.</p></div>{field("alt")}</FormSection>
        <FormSection number={6} title="Change Note"><label htmlFor="record-change-note" className="block text-xs font-semibold leading-6 text-heritage">Describe your proposed changes</label><textarea id="record-change-note" value={note} onChange={(event) => setNote(event.target.value)} rows={3} className={`min-h-28 w-full min-w-0 rounded-lg border border-transparent bg-[#eef2ff] p-3 text-sm leading-6 ${adminFocus}`} /><p className="text-xs leading-6 text-[#59615c]">Optional. This note is included in the local preview only.</p></FormSection>
        {!ready && <p className="rounded-lg bg-[#ffdad6] p-3 text-xs leading-6 text-[#93000a]">This editing preview needs JavaScript. No record can be submitted or updated.</p>}
        <div data-record-edit-actions className="fixed inset-x-0 bottom-0 z-30 border-t border-[#e5e8ee] bg-parchment/95 p-3 pb-[max(0.75rem,env(safe-area-inset-bottom))] backdrop-blur-md lg:static lg:rounded-xl lg:border lg:bg-white lg:p-4"><div className="mx-auto grid max-w-2xl min-w-0 grid-cols-2 gap-2 lg:max-w-none"><Link href={recordsHref} className={`flex min-h-12 items-center justify-center rounded-lg bg-[#e0e8fc] px-3 py-3 text-center text-xs font-semibold leading-6 text-heritage ${adminFocus}`}>Cancel</Link><button type="submit" className={`flex min-h-12 min-w-0 items-center justify-center gap-1.5 rounded-lg bg-[#a23e18] px-3 py-3 text-xs font-semibold leading-6 text-white disabled:cursor-not-allowed disabled:opacity-60 ${adminFocus}`}><Icon name="eye" className="h-4 w-4 shrink-0" /><span>Preview Changes</span></button></div></div>
      </fieldset></form>}
    </div></div>
    {confirmation && <RecordPreviewDialog onClose={() => setConfirmation(null)}><p id="record-preview-dialog-note" className="rounded-lg bg-[#e6edfc] p-3 text-xs leading-6 text-[#414844]">Nothing will be sent to a server. Confirming only displays these proposed changes in memory.</p><p className="text-xs font-semibold leading-6 text-heritage">{record.fields.title}</p><ChangesList changes={confirmation.changes} /><div className="rounded-lg bg-white p-3"><h3 className={recordsMeta}>Your Change Note</h3><p className="mt-2 whitespace-pre-wrap text-xs leading-6 text-[#414844]"><Literal fallback="No change note entered.">{confirmation.note.trim() ? confirmation.note : null}</Literal></p></div><div className="flex flex-col gap-2 sm:flex-row"><button type="button" onClick={() => setConfirmation(null)} className={`min-h-12 flex-1 rounded-lg bg-[#e0e8fc] px-4 py-3 text-xs font-semibold leading-6 text-heritage ${adminFocus}`}>Back to Editing</button><button type="button" onClick={confirm} className={`min-h-12 flex-1 rounded-lg bg-heritage px-4 py-3 text-xs font-semibold leading-6 text-white ${adminFocus}`}>Confirm Local Preview</button></div></RecordPreviewDialog>}
  </AdminRecordsFrame></LocalizedContent>;
}
export function UnavailableHeritageRecordScreen() {
  const [feedback, setFeedback] = useState("");
  return <LocalizedContent><AdminRecordsFrame feedback={feedback} onFeedback={setFeedback}><section className={`${recordsPanel} space-y-3`}><h1 className={recordsHeading}>Heritage record not available</h1><p className="text-xs leading-6 text-[#414844]">This preview only supports the existing local pilot records. No record was found or changed.</p><Link href={recordsHref} className={`inline-flex min-h-12 items-center rounded-lg bg-[#e0e8fc] px-4 py-3 text-xs leading-6 text-heritage ${adminFocus}`}>Back to Heritage Records</Link></section></AdminRecordsFrame></LocalizedContent>;
}
