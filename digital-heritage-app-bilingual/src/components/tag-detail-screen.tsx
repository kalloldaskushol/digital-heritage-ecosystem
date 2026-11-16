"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { Icon } from "@/components/icon";
import { AdminTagsFrame, focusTagElement, IllustrativeTagBadge, TagFieldsEditor, TagPreviewSummary, useTagPreviewReady } from "@/components/admin-tags-ui";
import { RecordPillarBadge } from "@/components/admin-records-ui";
import { mediaFocus as focus, mediaHeading as heading, mediaMeta as meta, mediaPanel as panel } from "@/lib/admin-media-styles";
import { createTagChangePreview, illustrativeTagRecord, proposedTagChanges, tagNameError, type TagExample, type TagFields, type TagPreview } from "@/lib/tag-preview";

export function TagDetailScreen({ tag }: { tag: TagExample }) {
  const ready = useTagPreviewReady();
  const record = illustrativeTagRecord(tag)!;
  const [fields, setFields] = useState<TagFields>({ ...tag.fields });
  const [error, setError] = useState("");
  const [feedback, setFeedback] = useState("");
  const [preview, setPreview] = useState<TagPreview | null>(null);
  const [completed, setCompleted] = useState(false);
  const nameRef = useRef<HTMLInputElement>(null);
  const summaryRef = useRef<HTMLHeadingElement>(null);
  const feedbackRef = useRef<HTMLParagraphElement>(null);
  const editingRef = useRef(false);
  useEffect(() => { if (preview) focusTagElement(summaryRef.current); else if (editingRef.current) { editingRef.current = false; focusTagElement(nameRef.current); } }, [preview, completed]);
  const update = (field: keyof TagFields, value: string) => { setFields((current) => ({ ...current, [field]: value })); setFeedback(""); if (field === "name") setError(""); };
  const openPreview = () => {
    const message = tagNameError(fields); setError(message); setFeedback("");
    if (message) { focusTagElement(nameRef.current); return; }
    if (!proposedTagChanges(tag.fields, fields).length) { setFeedback("No changes to preview."); return; }
    setCompleted(false); setPreview(createTagChangePreview(tag, fields));
  };
  useEffect(() => { if (feedback) focusTagElement(feedbackRef.current); }, [feedback]);
  return <LocalizedContent><AdminTagsFrame>
    <Link href="/admin/tags" className={`inline-flex min-h-12 items-center gap-2 rounded-lg text-xs font-semibold leading-6 text-[#a23e18] ${focus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" /><span>Back to Tags Manager</span></Link>
    <div><h1 className="font-serif text-2xl font-semibold leading-8 text-heritage-deep">Tag Detail Preview</h1><p lang="bn" className="mt-1 font-bangla text-base leading-7 text-[#a23e18]">ট্যাগ বিবরণ প্রিভিউ</p></div>
    <p className="rounded-xl bg-[#eef2ff] p-4 text-xs leading-6 text-[#414844]">Illustrative tag — not an assigned record classification.</p>
    <section aria-labelledby="tag-baseline-title" className={`${panel} space-y-3`}><div className="flex min-w-0 flex-wrap items-start gap-2"><RecordPillarBadge pillar={tag.pillar} /><IllustrativeTagBadge /></div><h2 id="tag-baseline-title" className={heading}>{tag.fields.name}</h2><div className="rounded-lg bg-[#eef2ff] p-3"><p className={meta}>Existing Example Description</p><p className="mt-1 text-sm leading-7 text-[#414844]">{tag.fields.description}</p></div></section>
    <section aria-labelledby="tag-association-title" className="space-y-3"><h2 id="tag-association-title" className={heading}>Illustrative Associated Record</h2><article aria-label={record.fields.title} className="min-w-0 overflow-hidden rounded-xl border border-[#e5e8ee] bg-white"><div className="relative h-60 bg-[#e0e8fc] sm:h-72"><Image fill unoptimized sizes="(max-width: 639px) 100vw, 580px" src={record.image.src} alt={record.image.alt} className={`h-full w-full ${record.imageFit === "contain" ? "object-contain" : "object-cover"}`} /></div><div className="space-y-3 p-4"><h3 className={heading}>{record.fields.title}</h3>{record.fields.titleBangla && <p lang="bn" className="font-bangla text-base leading-7 text-[#a23e18]">{record.fields.titleBangla}</p>}<p className="flex items-start gap-1.5 text-xs leading-6 text-[#414844]"><Icon name="location" className="mt-1 h-4 w-4 shrink-0 text-[#a23e18]" /><span>{record.location}</span></p><RecordPillarBadge pillar={record.pillar} /><p className="rounded-lg bg-[#eef2ff] p-3 text-xs leading-6 text-[#414844]">This association is an example, not a saved tag assignment.</p><Link href={record.href!} className={`flex min-h-12 w-full min-w-0 items-start justify-center gap-2 rounded-lg bg-heritage px-3 py-3 text-center text-xs font-semibold leading-6 text-white ${focus}`}><Icon name="book-open" className="mt-1 h-4 w-4 shrink-0" /><span>Open Heritage Record</span></Link></div></article></section>
    {!preview ? <>
      <section aria-labelledby="tag-edit-title" className="space-y-3"><h2 id="tag-edit-title" className={heading}>Preview Tag Changes</h2><p className="text-xs leading-6 text-[#414844]">Preview changes to this example label. No actual tag or record assignment is edited.</p><div className={`${panel} space-y-4`}><TagFieldsEditor proposed fields={fields} update={update} prefix="tag-edit" disabled={!ready} nameRef={nameRef} nameError={error} pillarControl={<div className="space-y-1"><p className="text-xs font-semibold leading-6 text-heritage">Pillar (Read-only)</p><p className="rounded-lg bg-[#e0e8fc] p-3 text-sm font-semibold leading-6 text-heritage">{tag.pillar}</p><p className="text-xs leading-6 text-[#59615c]">Pillar is fixed to {tag.pillar}; this preview does not reclassify records.</p></div>} /><p ref={feedbackRef} tabIndex={-1} role="status" aria-label="Tag change feedback" aria-live="polite" className={feedback ? "rounded-lg bg-[#e0e8fc] p-3 text-xs leading-6 text-heritage outline-none" : "sr-only"}>{feedback}</p>
        <div data-tag-edit-actions className="sticky bottom-0 z-20 grid min-w-0 grid-cols-2 gap-2 rounded-xl bg-parchment/95 p-2 pb-[max(.5rem,env(safe-area-inset-bottom))] backdrop-blur-md"><button type="button" disabled={!ready} onClick={() => { setFields({ ...tag.fields }); setError(""); setFeedback("Changes discarded. No tag or record assignment was changed."); }} className={`min-h-12 min-w-0 rounded-lg bg-[#e0e8fc] px-3 py-3 text-xs font-semibold leading-6 text-heritage disabled:opacity-60 ${focus}`}>Cancel Changes</button><button type="button" disabled={!ready} onClick={openPreview} className={`min-h-12 min-w-0 rounded-lg bg-[#a23e18] px-3 py-3 text-xs font-semibold leading-6 text-white disabled:opacity-60 ${focus}`}>Preview Tag Changes</button></div>
      </div></section>
      {!ready && <p className="rounded-lg bg-[#ffdad6] p-3 text-xs leading-6 text-[#93000a]">JavaScript is needed for the local preview. No tag change can be submitted from this page.</p>}
    </> : <TagPreviewSummary preview={preview} completed={completed} headingRef={summaryRef} onEdit={() => { editingRef.current = true; setCompleted(false); setPreview(null); }} onConfirm={() => setCompleted(true)} />}
  </AdminTagsFrame></LocalizedContent>;
}
export function UnknownTagScreen() {
  return <LocalizedContent><AdminTagsFrame><section className={panel}><h1 className={heading}>Example tag not available</h1><p className="mt-3 text-xs leading-6 text-[#414844]">This tag is not part of the local interface examples. Tag management is not connected.</p><Link href="/admin/tags" className={`mt-4 inline-flex min-h-12 items-center gap-2 rounded-lg text-xs font-semibold leading-6 text-heritage ${focus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" /><span>Back to Tags Manager</span></Link></section></AdminTagsFrame></LocalizedContent>;
}
