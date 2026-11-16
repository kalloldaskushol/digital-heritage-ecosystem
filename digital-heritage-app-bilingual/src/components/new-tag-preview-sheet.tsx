"use client";

import { LocalizedContent } from '@/components/language-provider';
import { useEffect, useRef, useState, type KeyboardEvent } from "react";
import { Icon } from "@/components/icon";
import { focusTagElement, TagFieldsEditor, TagPreviewSummary } from "@/components/admin-tags-ui";
import { mediaFocus as focus, mediaHeading as heading } from "@/lib/admin-media-styles";
import { createNewTagPreview, emptyNewTag, newTagErrors, tagPillars, type NewTagFields, type TagFields, type TagPreview } from "@/lib/tag-preview";

export function NewTagPreviewSheet({ onClose }: { onClose: () => void }) {
  const dialogRef = useRef<HTMLDialogElement>(null);
  const closeRef = useRef<HTMLButtonElement>(null);
  const nameRef = useRef<HTMLInputElement>(null);
  const pillarRef = useRef<HTMLSelectElement>(null);
  const summaryRef = useRef<HTMLHeadingElement>(null);
  const editingRef = useRef(false);
  const [fields, setFields] = useState<NewTagFields>({ ...emptyNewTag });
  const [errors, setErrors] = useState<Partial<Record<"name" | "pillar", string>>>({});
  const [preview, setPreview] = useState<TagPreview | null>(null);
  const [completed, setCompleted] = useState(false);
  useEffect(() => {
    const dialog = dialogRef.current!;
    const opener = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    const previousOverflow = document.body.style.overflow;
    dialog.showModal(); document.body.style.overflow = "hidden"; closeRef.current?.focus();
    return () => { dialog.close(); document.body.style.overflow = previousOverflow; if (opener?.isConnected) opener.focus({ preventScroll: true }); };
  }, []);
  useEffect(() => { if (preview) focusTagElement(summaryRef.current); else if (editingRef.current) { editingRef.current = false; focusTagElement(nameRef.current); } }, [preview, completed]);
  const update = (field: keyof TagFields, value: string) => { setFields((current) => ({ ...current, [field]: value })); if (field === "name") setErrors((current) => ({ ...current, name: undefined })); };
  const openPreview = () => {
    const nextErrors = newTagErrors(fields); setErrors(nextErrors);
    if (nextErrors.name || nextErrors.pillar) { focusTagElement(nextErrors.name ? nameRef.current : pillarRef.current); return; }
    setCompleted(false); setPreview(createNewTagPreview(fields));
  };
  const trap = (event: KeyboardEvent<HTMLDialogElement>) => {
    if (event.key !== "Tab") return;
    const controls = [...dialogRef.current!.querySelectorAll<HTMLElement>('button:not(:disabled), input:not(:disabled), select:not(:disabled), textarea:not(:disabled), a[href]')].filter((node) => node.getClientRects().length);
    if (event.shiftKey && document.activeElement === controls[0]) { event.preventDefault(); controls.at(-1)?.focus(); }
    else if (!event.shiftKey && document.activeElement === controls.at(-1)) { event.preventDefault(); controls[0]?.focus(); }
  };
  return <LocalizedContent><dialog ref={dialogRef} aria-modal="true" aria-labelledby="new-tag-sheet-title" aria-describedby="new-tag-sheet-note" onKeyDown={trap} onCancel={(event) => { event.preventDefault(); onClose(); }} onClick={(event) => {
    if (event.target !== event.currentTarget) return;
    const rect = event.currentTarget.getBoundingClientRect();
    if (event.clientX < rect.left || event.clientX > rect.right || event.clientY < rect.top || event.clientY > rect.bottom) onClose();
  }} className="fixed inset-x-0 bottom-0 top-auto mx-auto mb-0 max-h-[90dvh] w-[calc(100%_-_1rem)] max-w-[620px] overflow-y-auto rounded-t-2xl border-0 bg-parchment p-0 text-ink shadow-2xl [overflow-wrap:anywhere] backdrop:bg-[#11231b]/50 backdrop:backdrop-blur-sm">
    <div className="space-y-4 p-4 pb-[max(1rem,env(safe-area-inset-bottom))]"><div className="flex min-w-0 items-start justify-between gap-2"><div className="min-w-0"><h2 id="new-tag-sheet-title" className={heading}>Preview New Tag</h2><p id="new-tag-sheet-note" className="mt-1 text-xs leading-6 text-[#414844]">Local preview only. No tag will be created or assigned.</p></div><button ref={closeRef} type="button" onClick={onClose} aria-label="Close new tag preview" className={`grid h-12 w-12 shrink-0 place-items-center rounded-lg bg-[#e0e8fc] text-heritage ${focus}`}><Icon name="x" className="h-5 w-5" /></button></div>
      {!preview ? <><TagFieldsEditor fields={fields} update={update} prefix="new-tag" disabled={false} nameRef={nameRef} nameError={errors.name} pillarControl={<div className="space-y-1"><label htmlFor="new-tag-pillar" className="block text-xs font-semibold leading-6 text-heritage">Pillar</label><select ref={pillarRef} id="new-tag-pillar" value={fields.pillar} onChange={(event) => { setFields((current) => ({ ...current, pillar: event.target.value as NewTagFields["pillar"] })); setErrors((current) => ({ ...current, pillar: undefined })); }} aria-invalid={!!errors.pillar} aria-describedby={`new-tag-pillar-note${errors.pillar ? " new-tag-pillar-error" : ""}`} className={`min-h-12 w-full min-w-0 rounded-lg border border-[#e5e8ee] bg-[#eef2ff] p-3 text-sm leading-6 ${focus}`}><option value="">Choose a pillar</option>{tagPillars.map((pillar) => <option key={pillar} value={pillar}>{pillar}</option>)}</select><p id="new-tag-pillar-note" className="text-xs leading-6 text-[#59615c]">Required for this local preview.</p>{errors.pillar && <p id="new-tag-pillar-error" role="alert" className="text-xs leading-6 text-[#93000a]">{errors.pillar}</p>}</div>} />
      <div className="grid min-w-0 grid-cols-2 gap-2"><button type="button" onClick={onClose} className={`min-h-12 min-w-0 rounded-lg bg-[#e0e8fc] px-3 py-3 text-xs font-semibold leading-6 text-heritage ${focus}`}>Cancel</button><button type="button" onClick={openPreview} className={`min-h-12 min-w-0 rounded-lg bg-[#a23e18] px-3 py-3 text-xs font-semibold leading-6 text-white ${focus}`}>Preview New Tag</button></div></> : <TagPreviewSummary preview={preview} completed={completed} headingRef={summaryRef} onEdit={() => { editingRef.current = true; setCompleted(false); setPreview(null); }} onConfirm={() => setCompleted(true)} onClose={onClose} />}
    </div>
  </dialog></LocalizedContent>;
}
