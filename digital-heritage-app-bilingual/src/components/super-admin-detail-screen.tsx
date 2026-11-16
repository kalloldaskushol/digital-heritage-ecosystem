"use client";

import { LocalizedContent } from '@/components/language-provider';
import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { AccessPreviewSheet } from "@/components/access-preview-sheet";
import { SuperAdminFrame, SuperTitle, ExampleBadge, ScopeEditor, PermissionEditor, NotesEditor, AccessError, useAccessPreviewReady, focusAccessElement, superPanel, superHeading, superButton, superFocus } from "@/components/super-admin-ui";
import { accessErrors, administratorChanges, administratorFields, changeDistrict, createAdministratorPreview, createRequestPreview, emptyRequestFields, requestErrors, scopeLabel, type AccessErrors, type AccessFields, type AccessPreview, type AdministratorExample, type RequestExample, type RequestFields } from "@/lib/super-admin-preview";

type DetailProps = { kind: "request"; entry: RequestExample } | { kind: "administrator"; entry: AdministratorExample };
export function SuperAdminDetailScreen(props: DetailProps) {
  const administrator = props.kind === "administrator";
  const initialFields = () => administrator ? { ...administratorFields(props.entry), decision: "" as const } : emptyRequestFields();
  const [fields, setFields] = useState<RequestFields>(initialFields);
  const [errors, setErrors] = useState<AccessErrors>({});
  const [feedback, setFeedback] = useState("");
  const [preview, setPreview] = useState<AccessPreview | null>(null);
  const districtRef = useRef<HTMLSelectElement>(null);
  const upazilaRef = useRef<HTMLSelectElement>(null);
  const decisionRef = useRef<HTMLInputElement>(null);
  const feedbackRef = useRef<HTMLParagraphElement>(null);
  const editingRef = useRef(false);
  const ready = useAccessPreviewReady();
  const update = (next: Partial<RequestFields>) => { setFields((current) => ({ ...current, ...next })); setErrors({}); setFeedback(""); };
  const reset = () => { setFields(initialFields()); setErrors({}); setPreview(null); setFeedback("Preview cancelled. No access or permissions were changed."); };
  const openPreview = () => {
    const nextErrors = administrator ? accessErrors(fields) : requestErrors(fields);
    setFeedback(""); setErrors(nextErrors);
    if (Object.keys(nextErrors).length) { focusAccessElement(nextErrors.decision ? decisionRef.current : nextErrors.district ? districtRef.current : upazilaRef.current); return; }
    if (administrator) {
      if (!administratorChanges(props.entry, fields).length) { setFeedback("No changes to preview."); return; }
      setPreview(createAdministratorPreview(props.entry, fields));
    } else setPreview(createRequestPreview(props.entry, fields));
  };
  useEffect(() => { if (feedback) focusAccessElement(feedbackRef.current); }, [feedback]);
  useEffect(() => { if (!preview && editingRef.current) { editingRef.current = false; focusAccessElement(administrator ? districtRef.current : decisionRef.current); } }, [preview, administrator]);
  const back = administrator ? "/super-admin/administrators" : "/super-admin/requests";
  return <LocalizedContent><SuperAdminFrame active={administrator ? "Administrators" : "Admin Access Requests"}>
    <div className="flex min-w-0 flex-wrap items-center justify-between gap-2"><Link href={back} className={`flex min-h-12 items-center rounded-lg text-xs font-semibold leading-6 text-heritage ${superFocus}`}>{administrator ? "Back to Administrators" : "Back to Requests"}</Link><ExampleBadge administrator={administrator} /></div>
    <SuperTitle title={administrator ? "Administrator Detail" : "Admin Request Detail"} bangla={administrator ? "প্রশাসকের বিবরণ" : "অ্যাডমিন আবেদনের বিবরণ"} />
    <section aria-labelledby="access-baseline-title" className={`${superPanel} space-y-3`}><h2 id="access-baseline-title" className={superHeading}>{administrator ? "Example Access Baseline" : "Applicant Information"}</h2><div className="flex min-w-0 items-start gap-3"><span aria-hidden="true" className="grid h-12 w-12 shrink-0 place-items-center rounded-xl bg-heritage font-serif text-xl text-white">{props.entry.name.at(-1)}</span><div className="min-w-0"><h3 className="text-sm font-semibold leading-7 text-heritage">{props.entry.name}</h3><p className="text-xs leading-6 text-[#a23e18]">{administrator ? "Role: Administrator" : props.entry.background}</p></div></div>
      {administrator ? <><dl className="space-y-3 rounded-lg bg-[#eef2ff] p-3"><div><dt className="text-xs font-semibold leading-6 text-[#59615c]">Example access status</dt><dd className="text-sm leading-7">{props.entry.access}</dd></div><div><dt className="text-xs font-semibold leading-6 text-[#59615c]">Example scope</dt><dd className="text-sm leading-7">{scopeLabel(props.entry.scope)}</dd></div><div><dt className="text-xs font-semibold leading-6 text-[#59615c]">Example permissions</dt><dd className="whitespace-pre-wrap text-sm leading-7">{props.entry.permissions.join("\n") || "None selected"}</dd></div></dl><p className="text-xs leading-6 text-[#414844]">These settings describe an illustrative example, not a real account.</p></> : <dl className="space-y-3 rounded-lg bg-[#eef2ff] p-3"><div><dt className="text-xs font-semibold leading-6 text-[#59615c]">Experience</dt><dd className="text-sm leading-7">Not provided in this example</dd></div><div><dt className="text-xs font-semibold leading-6 text-[#59615c]">Motivation</dt><dd className="text-sm leading-7">{props.entry.motivation}</dd></div></dl>}
    </section>
    {!administrator && <section aria-labelledby="requested-scope-title" className={`${superPanel} space-y-3`}><h2 id="requested-scope-title" className={superHeading}>Requested Geographic Scope</h2><p className="rounded-lg bg-[#eef2ff] p-3 text-sm leading-7">{scopeLabel(props.entry.scope)}</p><p className="text-xs leading-6 text-[#414844]">Requested scope is not assigned access.</p></section>}
    <p ref={feedbackRef} tabIndex={-1} role="status" aria-live="polite" className={feedback ? "rounded-xl bg-[#e6edfc] p-4 text-sm leading-7 text-heritage outline-none" : "sr-only"}>{feedback}</p>
    <fieldset disabled={!ready} className="min-w-0 space-y-5"><legend className="sr-only">{administrator ? "Administrator access proposal" : "Request decision proposal"}</legend>
      {!administrator && <section aria-labelledby="proposed-decision-title" className={`${superPanel} space-y-3`}><h2 id="proposed-decision-title" className={superHeading}>Proposed Decision</h2><p className="text-xs leading-6 text-[#414844]">Choose a decision for this local preview. No application is processed.</p><div role="radiogroup" aria-label="Proposed Decision" aria-invalid={!!errors.decision} aria-describedby={errors.decision ? "decision-error" : undefined} className="space-y-2">{(["approve", "reject"] as const).map((decision) => <label key={decision} className="flex min-h-12 min-w-0 cursor-pointer items-start gap-3 rounded-lg bg-[#eef2ff] p-3 text-sm leading-6"><input ref={decision === "approve" ? decisionRef : undefined} type="radio" name="access-decision" value={decision} checked={fields.decision === decision} onChange={() => update({ decision })} className="mt-1 h-5 w-5 shrink-0 accent-[#a23e18]" /><span>{decision === "approve" ? "Approve access" : "Reject request"}</span></label>)}</div><AccessError id="decision-error" message={errors.decision} /></section>}
      {(administrator || fields.decision === "approve") && <><ScopeEditor fields={fields} errors={errors} districtRef={districtRef} upazilaRef={upazilaRef} setDistrict={(district) => { setFields((current) => changeDistrict(current, district)); setErrors({}); setFeedback(""); }} setUpazila={(upazila) => update({ upazila })} /><PermissionEditor fields={fields} update={(permissions: AccessFields["permissions"]) => update({ permissions })} /></>}
      {administrator && <section aria-labelledby="proposed-status-title" className={`${superPanel} space-y-3`}><h2 id="proposed-status-title" className={superHeading}>Proposed Access Status</h2><div role="radiogroup" aria-label="Proposed Access Status" className="grid min-w-0 grid-cols-2 gap-2">{(["Active", "Suspended"] as const).map((access) => <label key={access} className="flex min-h-12 min-w-0 cursor-pointer items-start gap-2 rounded-lg bg-[#eef2ff] p-3 text-sm leading-6"><input type="radio" name="access-status" checked={fields.access === access} onChange={() => update({ access })} className="mt-1 h-5 w-5 shrink-0 accent-[#a23e18]" /><span className="min-w-0">{access}</span></label>)}</div><p className="text-xs leading-6 text-[#414844]">Suspending this preview does not affect a real account.</p></section>}
      <NotesEditor administrator={administrator} notes={fields.notes} update={(notes) => update({ notes })} />
      {!ready && <p className="rounded-lg bg-[#e6edfc] p-3 text-xs leading-6 text-[#414844]">JavaScript is required for a local preview. No fields can be submitted.</p>}
      <div data-access-actions className="sticky bottom-0 z-20 grid min-w-0 grid-cols-2 gap-2 rounded-xl border border-[#e5e8ee] bg-white/95 p-2 pb-[max(.5rem,env(safe-area-inset-bottom))] shadow-md backdrop-blur-md"><button type="button" onClick={reset} className={`${superButton} bg-[#eef2ff] text-heritage`}>{administrator ? "Cancel Changes" : "Cancel Preview"}</button><button type="button" onClick={openPreview} className={`${superButton} bg-[#a23e18] text-white`}>{administrator ? "Preview Changes" : "Preview Decision"}</button></div>
    </fieldset>
    {preview && <AccessPreviewSheet preview={preview} onClose={() => setPreview(null)} onEdit={() => { editingRef.current = true; setPreview(null); }} />}
  </SuperAdminFrame></LocalizedContent>;
}
