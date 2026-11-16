"use client";

import { LocalizedContent, Literal } from '@/components/language-provider';
import { useEffect, useRef, useState, type KeyboardEvent } from "react";
import { Icon } from "@/components/icon";
import { focusAccessElement, superButton, superHeading, superFocus } from "@/components/super-admin-ui";
import { scopeLabel, type AccessPreview } from "@/lib/super-admin-preview";

export function AccessPreviewSheet({ preview, onClose, onEdit }: { preview: AccessPreview; onClose: () => void; onEdit: () => void }) {
  const dialogRef = useRef<HTMLDialogElement>(null);
  const headingRef = useRef<HTMLHeadingElement>(null);
  const [completed, setCompleted] = useState(false);
  const title = completed ? "Local preview completed." : preview.kind === "request" ? "Decision Preview Summary" : "Changes Preview Summary";
  useEffect(() => {
    const dialog = dialogRef.current!;
    const opener = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    const overflow = document.body.style.overflow;
    dialog.showModal(); document.body.style.overflow = "hidden"; focusAccessElement(headingRef.current);
    return () => { dialog.close(); document.body.style.overflow = overflow; if (opener?.isConnected) opener.focus({ preventScroll: true }); };
  }, []);
  useEffect(() => { if (completed) focusAccessElement(headingRef.current); }, [completed]);
  const trap = (event: KeyboardEvent<HTMLDialogElement>) => {
    if (event.key !== "Tab") return;
    const controls = [...dialogRef.current!.querySelectorAll<HTMLElement>('button:not(:disabled), a[href]')].filter((node) => node.getClientRects().length);
    if (event.shiftKey && (document.activeElement === controls[0] || document.activeElement === headingRef.current)) { event.preventDefault(); controls.at(-1)?.focus(); }
    else if (!event.shiftKey && document.activeElement === controls.at(-1)) { event.preventDefault(); controls[0]?.focus(); }
  };
  return <LocalizedContent><dialog ref={dialogRef} aria-modal="true" aria-labelledby="access-summary-title" aria-describedby="access-summary-note" onKeyDown={trap} onCancel={(event) => { event.preventDefault(); onClose(); }} onClick={(event) => { if (event.target !== event.currentTarget) return; const rect = event.currentTarget.getBoundingClientRect(); if (event.clientX < rect.left || event.clientX > rect.right || event.clientY < rect.top || event.clientY > rect.bottom) onClose(); }} className="fixed inset-x-0 bottom-0 top-auto mx-auto mb-0 max-h-[90dvh] w-[calc(100%_-_1rem)] max-w-[620px] overflow-y-auto rounded-t-2xl border-0 bg-parchment p-0 text-ink shadow-2xl [overflow-wrap:anywhere] backdrop:bg-[#11231b]/50 backdrop:backdrop-blur-sm">
    <div className="space-y-4 p-4 pb-[max(1rem,env(safe-area-inset-bottom))]"><div className="flex min-w-0 items-start justify-between gap-2"><h2 ref={headingRef} id="access-summary-title" tabIndex={-1} className={`${superHeading} min-w-0 outline-none`}>{title}</h2><button type="button" onClick={onClose} aria-label="Close access preview" className={`grid h-12 w-12 shrink-0 place-items-center rounded-lg bg-[#e0e8fc] text-heritage ${superFocus}`}><Icon name="x" className="h-5 w-5" /></button></div>
      <p id="access-summary-note" className="rounded-lg bg-[#e0e8fc] p-3 text-xs leading-6 text-[#414844]">Local preview only. Nothing is sent to a server or saved as an access assignment.</p><p className="text-sm font-semibold leading-7 text-heritage">{preview.name}</p>
      {preview.kind === "request" ? <dl className="space-y-3 rounded-lg bg-white p-4"><div><dt className="text-xs font-semibold leading-6 text-[#59615c]">Proposed decision</dt><dd className="text-sm leading-7">{preview.decision === "approve" ? "Approve access" : "Reject request"}</dd></div>{preview.scope && <div><dt className="text-xs font-semibold leading-6 text-[#59615c]">Proposed scope</dt><dd className="text-sm leading-7">{scopeLabel(preview.scope)}</dd></div>}{preview.permissions && <div><dt className="text-xs font-semibold leading-6 text-[#59615c]">Proposed permissions</dt><dd className="whitespace-pre-wrap text-sm leading-7">{preview.permissions.join("\n") || "None selected"}</dd></div>}</dl> : <div className="space-y-3">{preview.changes.map((change) => <article key={change.field} aria-label={change.label} className="space-y-2 rounded-lg bg-white p-4"><h3 className="text-sm font-semibold leading-7 text-heritage">{change.label}</h3><dl className="space-y-3">{[["Current example", change.current], ["Proposed", change.proposed]].map(([label, value]) => <div key={label}><dt className={`inline-block rounded px-2 py-1 text-xs leading-6 ${label === "Current example" ? "bg-[#ffdad6] text-[#93000a]" : "bg-[#c1ecd4] text-heritage"}`}>{label}</dt><dd className="mt-1 whitespace-pre-wrap text-sm leading-7">{value}</dd></div>)}</dl>{change.field === "permissions" && <div className="space-y-1 text-xs leading-6 text-[#414844]"><p>Added: {preview.added.join(", ") || "None"}</p><p>Removed: {preview.removed.join(", ") || "None"}</p></div>}</article>)}</div>}
      <div className="rounded-lg bg-white p-4"><h3 className="text-xs font-semibold leading-6 text-[#59615c]">{preview.kind === "request" ? "Review Notes" : "Change Notes"}</h3><p className="mt-1 whitespace-pre-wrap text-sm leading-7"><Literal fallback="No notes provided.">{preview.notes}</Literal></p></div>
      {completed && <p role="status" className="rounded-xl bg-heritage p-4 text-sm leading-7 text-white">{preview.kind === "request" ? "No request was processed and no administrator access was granted or removed." : "No administrator scope, permissions or access status was changed."}</p>}
      <div data-access-summary-actions className="grid min-w-0 grid-cols-2 gap-2"><button type="button" onClick={onEdit} className={`${superButton} bg-[#e0e8fc] text-heritage`}>Edit Preview</button><button type="button" onClick={completed ? onClose : () => setCompleted(true)} className={`${superButton} bg-heritage text-white`}>{completed ? "Close Preview" : "Confirm Local Preview"}</button></div>
    </div>
  </dialog></LocalizedContent>;
}
