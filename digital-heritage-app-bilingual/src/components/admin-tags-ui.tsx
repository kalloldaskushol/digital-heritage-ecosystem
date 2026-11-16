"use client";

import { LocalizedContent, Literal } from '@/components/language-provider';
import Link from "next/link";
import { useEffect, useState, useSyncExternalStore, type ReactNode, type RefObject } from "react";
import { AdminWorkspaceChrome, adminDeferredMessage } from "@/components/admin-workspace-chrome";
import { mediaFocus as focus, mediaHeading as heading, mediaMeta as meta } from "@/lib/admin-media-styles";
import type { TagFields, TagPreview } from "@/lib/tag-preview";

const subscribe = () => () => {};
export const useTagPreviewReady = () => useSyncExternalStore(subscribe, () => true, () => false);
export function focusTagElement(element: HTMLElement | null) {
  if (!element) return;
  element.focus({ preventScroll: true });
  if (element.closest("dialog")) { element.scrollIntoView({ block: "nearest", behavior: "instant" }); return; }
  const height = document.querySelector("[data-admin-tags-screen] header")?.getBoundingClientRect().height ?? 120;
  window.scrollTo({ top: Math.max(0, element.getBoundingClientRect().top + window.scrollY - height - 16), behavior: "instant" });
}
export function AdminTagsFrame({ children }: { children: ReactNode }) {
  const [feedback, setFeedback] = useState("");
  useEffect(() => { if (feedback) window.scrollTo({ top: 0, behavior: "instant" }); }, [feedback]);
  return <LocalizedContent><div data-admin-tags-screen data-admin-workspace-screen className="min-h-screen bg-[#edf0f5] [overflow-wrap:anywhere]">
    <div className="relative mx-auto min-h-screen max-w-[1440px] bg-parchment lg:pl-60">
      <AdminWorkspaceChrome active="Tags Manager" skipLabel="Skip to tag content" onDeferred={(label) => setFeedback(adminDeferredMessage(label))} />
      <main id="admin-main" tabIndex={-1} className="mx-auto min-w-0 max-w-[620px] space-y-4 px-3 py-3 outline-none sm:px-5 sm:py-5">
        <div role="status" aria-label="Workspace feedback" aria-live="polite" aria-atomic="true" className={feedback ? "rounded-xl bg-[#eaf1ed] p-4 text-xs leading-6 text-heritage" : "sr-only"}>{feedback}</div>
        {children}
        <p className="px-2 py-4 text-center font-mono text-[10px] leading-6 text-[#414844]">Local prototype — no tags or record assignments are saved or sent to a server.</p>
      </main>
    </div>
  </div></LocalizedContent>;
}
export function IllustrativeTagBadge() { return <LocalizedContent><span className="inline-block max-w-full rounded bg-[#e0e8fc] px-2 py-1 font-mono text-[10px] leading-5 text-[#414844]">Illustrative</span></LocalizedContent>; }
const fieldStyle = `min-h-12 w-full min-w-0 rounded-lg border border-[#e5e8ee] bg-[#eef2ff] p-3 text-sm leading-6 text-ink ${focus}`;
export function TagFieldsEditor({ fields, update, prefix, proposed = false, disabled, nameRef, nameError, pillarControl }: {
  fields: TagFields; update: (field: keyof TagFields, value: string) => void; prefix: string; proposed?: boolean;
  disabled: boolean; nameRef: RefObject<HTMLInputElement | null>; nameError?: string; pillarControl: ReactNode;
}) {
  return <LocalizedContent><fieldset disabled={disabled} className="min-w-0 space-y-4"><legend className="sr-only">{proposed ? "Tag change fields" : "New tag fields"}</legend>
    <div className="space-y-1"><label htmlFor={`${prefix}-name`} className="block text-xs font-semibold leading-6 text-heritage">{proposed ? "Proposed Tag Name" : "Tag name"}</label><input ref={nameRef} id={`${prefix}-name`} type="text" autoComplete="off" value={fields.name} onChange={(event) => update("name", event.target.value)} aria-invalid={!!nameError} aria-describedby={`${prefix}-name-note${nameError ? ` ${prefix}-name-error` : ""}`} className={fieldStyle} /><p id={`${prefix}-name-note`} className="text-xs leading-6 text-[#59615c]">Required</p>{nameError && <p id={`${prefix}-name-error`} role="alert" className="text-xs leading-6 text-[#93000a]">{nameError}</p>}</div>
    <div className="space-y-1"><label htmlFor={`${prefix}-bangla`} className="block text-xs font-semibold leading-6 text-heritage">{proposed ? "Proposed Bangla Name" : "Bangla name (optional)"}</label><input id={`${prefix}-bangla`} type="text" autoComplete="off" value={fields.banglaName} onChange={(event) => update("banglaName", event.target.value)} aria-describedby={`${prefix}-bangla-note`} className={`${fieldStyle} font-bangla`} /><p id={`${prefix}-bangla-note`} className="text-xs leading-6 text-[#59615c]">Optional</p></div>
    {pillarControl}
    <div className="space-y-1"><label htmlFor={`${prefix}-description`} className="block text-xs font-semibold leading-6 text-heritage">{proposed ? "Proposed Description" : "Description (optional)"}</label><textarea id={`${prefix}-description`} rows={3} value={fields.description} onChange={(event) => update("description", event.target.value)} aria-describedby={`${prefix}-description-note`} className={`${fieldStyle} min-h-28 resize-y`} /><p id={`${prefix}-description-note`} className="text-xs leading-6 text-[#59615c]">Optional</p></div>
  </fieldset></LocalizedContent>;
}
export function TagPreviewSummary({ preview, completed, headingRef, onEdit, onConfirm, onClose }: {
  preview: TagPreview; completed: boolean; headingRef: RefObject<HTMLHeadingElement | null>;
  onEdit: () => void; onConfirm: () => void; onClose?: () => void;
}) {
  return <LocalizedContent><section aria-labelledby="tag-summary-title" className="space-y-4 rounded-xl border border-[#e5e8ee] bg-white p-4">
    <h2 ref={headingRef} tabIndex={-1} id="tag-summary-title" className={`${heading} outline-none`}>{completed ? "Local preview completed." : preview.kind === "new" ? "New Tag Preview" : "Tag Change Preview"}</h2>
    <p className="rounded-lg bg-[#e0e8fc] p-3 text-xs leading-6 text-[#414844]">{preview.kind === "new" ? "Local tag preview — nothing has been created or assigned." : "Local preview only — no tag changes have been saved."}</p>
    <p className="text-xs leading-6 text-[#414844]">{preview.kind === "new" ? "Proposed pillar" : "Pillar (Unchanged)"}: <span className="font-semibold text-heritage">{preview.pillar}</span></p>
    {preview.kind === "new" ? <dl className="space-y-3 rounded-lg bg-[#eef2ff] p-4">{[["Tag Name", preview.fields.name], ["Bangla Name", preview.fields.banglaName], ["Description", preview.fields.description]].map(([label, value]) => <div key={label} className="min-w-0"><dt className={meta}>{label}</dt><dd lang={label === "Bangla Name" && value ? "bn" : undefined} className={`mt-1 whitespace-pre-wrap text-sm leading-7 text-ink ${label === "Bangla Name" && value ? "font-bangla" : ""}`}>{label === "Current example value" ? value || "None provided." : <Literal fallback="None provided.">{value}</Literal>}</dd></div>)}</dl> : <div className="space-y-3">{preview.changes.map((change) => <article key={change.field} aria-label={change.label} className="space-y-2 rounded-lg bg-[#eef2ff] p-3"><h3 className={meta}>{change.label}</h3><dl className="space-y-3">{[["Current example value", change.current], ["Proposed value", change.proposed]].map(([label, value]) => <div key={label} className="min-w-0"><dt className={`inline-block rounded px-2 py-1 text-xs leading-6 ${label.startsWith("Current") ? "bg-[#ffdad6] text-[#93000a]" : "bg-[#c1ecd4] text-heritage"}`}>{label}</dt><dd lang={change.field === "banglaName" && value ? "bn" : undefined} className={`mt-1 whitespace-pre-wrap text-sm leading-7 text-ink ${change.field === "banglaName" && value ? "font-bangla" : ""}`}>{label === "Current example value" ? value || "None provided." : <Literal fallback="None provided.">{value}</Literal>}</dd></div>)}</dl></article>)}</div>}
    {completed && <p role="status" className="rounded-xl bg-heritage p-4 text-sm leading-7 text-white">{preview.kind === "new" ? "No tag was created or assigned to a heritage record." : "No tag, record association or heritage classification was changed."}</p>}
    <div className="grid min-w-0 grid-cols-2 gap-2"><button type="button" onClick={onEdit} className={`min-h-12 min-w-0 rounded-lg bg-[#e0e8fc] px-3 py-3 text-xs font-semibold leading-6 text-heritage ${focus}`}>Edit Preview</button>{!completed ? <button type="button" onClick={onConfirm} className={`min-h-12 min-w-0 rounded-lg bg-heritage px-3 py-3 text-xs font-semibold leading-6 text-white ${focus}`}>Confirm Local Preview</button> : onClose ? <button type="button" onClick={onClose} className={`min-h-12 min-w-0 rounded-lg bg-heritage px-3 py-3 text-xs font-semibold leading-6 text-white ${focus}`}>Close Preview</button> : <Link href="/admin/tags" className={`flex min-h-12 min-w-0 items-center justify-center rounded-lg bg-heritage px-3 py-3 text-center text-xs font-semibold leading-6 text-white ${focus}`}>Return to Tags Manager</Link>}</div>
  </section></LocalizedContent>;
}
