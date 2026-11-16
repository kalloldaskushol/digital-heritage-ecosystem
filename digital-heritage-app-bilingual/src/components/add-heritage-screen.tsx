"use client";

import { LocalizedContent, Literal, useLanguage } from '@/components/language-provider';
import { translateText } from '@/lib/i18n/translate';
import Image from "next/image";
import Link from "next/link";
import { ChangeEvent, FormEvent, type MouseEvent, useEffect, useRef, useState } from "react";
import { Icon } from "@/components/icon";
import {
  contributionLocations,
  contributionPillars,
  defaultContributionDraft,
  type ContributionDraft,
} from "@/lib/heritage-data";
import { heritageImages } from "@/lib/heritage-images";
import { readContributionDraft, saveContributionDraft } from "@/lib/contribution-draft";

type Attachment = {
  id: string;
  kind: "image" | "audio";
  name: string;
  detail: string;
  sizeLabel?: string;
  duration?: string;
  src?: string;
  objectUrl?: boolean;
};

const initialAttachments: Attachment[] = [
  {
    id: "fixture-photo",
    kind: "image",
    name: "IMG_0921.jpg",
    detail: "Relic slab frontal",
    sizeLabel: "2.4 MB",
    src: heritageImages.jaintapurMegaliths.src,
  },
  {
    id: "fixture-audio",
    kind: "audio",
    name: "Voice Note",
    detail: "Chant narration excerpt",
    duration: "0:15",
  },
];

export function AddHeritageScreen() {
  const { locale } = useLanguage();
  // Only a new example is seeded in the opening language. Existing device
  // drafts and all edits remain literal, including after language switching.
  const [draft, setDraft] = useState<ContributionDraft>(() => ({
    ...defaultContributionDraft,
    title: translateText(defaultContributionDraft.title, locale),
    landmark: translateText(defaultContributionDraft.landmark, locale),
    description: translateText(defaultContributionDraft.description, locale),
    traditionBearer: translateText(defaultContributionDraft.traditionBearer, locale),
  }));
  const [attachments, setAttachments] = useState<Attachment[]>(initialAttachments);
  const [draftLoaded, setDraftLoaded] = useState(false);
  const [lastSaved, setLastSaved] = useState("Loading draft…");
  const [storageNotice, setStorageNotice] = useState("");
  const [autosaveEnabled, setAutosaveEnabled] = useState(false);
  const [toast, setToast] = useState("");
  const [submitState, setSubmitState] = useState<"idle" | "submitting" | "submitted">("idle");
  const [isPlaying, setIsPlaying] = useState(false);
  const fileInputRef = useRef<HTMLInputElement>(null);
  const titleInputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    const timer = window.setTimeout(() => {
      const saved = readContributionDraft();
      if (saved.draft) setDraft(saved.draft);
      setLastSaved(saved.draft ? "Saved on this device" : "Not saved yet");
      if (saved.invalid) setStorageNotice("The saved draft could not be read. Existing data was left untouched. Use Save Offline Draft to replace it with the form below.");
      if (!saved.storageAvailable) setStorageNotice("Device storage is unavailable. Your edits can be used here, but cannot be saved or restored after leaving this page.");
      setAutosaveEnabled(!saved.invalid);
      setDraftLoaded(true);
    }, 0);
    return () => window.clearTimeout(timer);
  }, []);

  useEffect(() => {
    if (!draftLoaded || !autosaveEnabled) return;
    const timer = window.setTimeout(() => {
      const saved = saveContributionDraft(draft);
      setLastSaved(saved ? "Auto-saved just now" : "Not saved");
      setStorageNotice(saved ? "" : "Draft could not be saved. Device storage may be unavailable or contain an unreadable draft. Your edits remain on this page only.");
    }, 700);
    return () => window.clearTimeout(timer);
  }, [draft, draftLoaded, autosaveEnabled]);

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 2600);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const updateDraft = <Key extends keyof ContributionDraft>(
    key: Key,
    value: ContributionDraft[Key],
  ) => setDraft((current) => ({ ...current, [key]: value }));

  const attachFiles = (event: ChangeEvent<HTMLInputElement>) => {
    const remaining = Math.max(0, 3 - attachments.length);
    const files = Array.from(event.target.files ?? []).slice(0, remaining);
    if (!files.length) {
      if (attachments.length >= 3) setToast("A maximum of three evidence items can be attached.");
      return;
    }

    const next = files.map<Attachment>((file, index) => ({
      id: `local-${Date.now()}-${index}`,
      kind: file.type.startsWith("audio/") ? "audio" : "image",
      name: file.name,
      detail: file.type.startsWith("audio/") ? "Local field audio" : "Local field photograph",
      sizeLabel: `${Math.max(0.1, file.size / 1024 / 1024).toFixed(1)} MB`,
      src: file.type.startsWith("audio/") ? undefined : URL.createObjectURL(file),
      objectUrl: !file.type.startsWith("audio/"),
    }));
    setAttachments((current) => [...current, ...next]);
    setToast(`${next.length} evidence item${next.length === 1 ? "" : "s"} attached locally.`);
    event.target.value = "";
  };

  const removeAttachment = (id: string) => {
    setAttachments((current) => {
      const target = current.find((item) => item.id === id);
      if (target?.objectUrl && target.src) URL.revokeObjectURL(target.src);
      return current.filter((item) => item.id !== id);
    });
  };

  const saveDraft = () => {
    if (!draftLoaded) return;
    const saved = saveContributionDraft(draft, true);
    setLastSaved(saved ? "Saved just now" : "Not saved");
    if (saved) {
      setAutosaveEnabled(true);
      setStorageNotice("");
    }
    setToast(saved ? "Offline prototype draft saved on this device." : "Draft could not be saved. Your edits remain on this page only.");
  };

  const preserveDraftOnNavigation = (event: MouseEvent<HTMLAnchorElement>) => {
    if (!draftLoaded) { event.preventDefault(); return; }
    // Flush pending autosave before this screen unmounts. Leave corrupt
    // stored data untouched; My Submissions explains the recovery state.
    if (autosaveEnabled && !saveContributionDraft(draft)) {
      event.preventDefault();
      setToast("Draft could not be saved. Your edits remain on this page only.");
    }
  };

  const submitDraft = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    if (!draft.title.trim()) {
      setToast("Add an asset title before continuing.");
      titleInputRef.current?.focus();
      return;
    }
    if (!draft.landmark.trim()) {
      setToast("Add a village, mauza, or local landmark before continuing.");
      return;
    }
    setSubmitState("submitting");
    window.setTimeout(() => {
      setSubmitState("submitted");
      setToast("Submitted for prototype curation. No data was sent to a server.");
    }, 900);
  };

  return (
    <LocalizedContent><div data-add-heritage-screen className="min-h-screen overflow-x-clip bg-[#f5f6f8] text-[#191c1e]">
      <header className="sticky top-0 z-40 border-b border-black/[0.03] bg-[#f8f9fb]/92 shadow-[0_4px_20px_-2px_rgba(17,24,39,0.04)] backdrop-blur-xl">
        <div className="mx-auto flex min-h-20 w-full max-w-[980px] items-center justify-between gap-2 px-5">
          <div className="flex min-w-0 items-center gap-2">
            <Link href="/" aria-label="Go back to Explore" className="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-[#f0f2f5] text-[#191c1e] hover:bg-[#e7e8ea]">
              <Icon name="arrow-left" className="h-5 w-5" />
            </Link>
            <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={34} height={34} className="h-8 w-8 shrink-0 object-contain" priority />
            <div className="min-w-0">
              <p className="truncate text-[10px] font-semibold uppercase tracking-wide text-[#b12e11] sm:text-[11px]">Digital Heritage Ecosystem</p>
              <h1 className="truncate text-[17px] font-semibold leading-6 tracking-[-0.01em] sm:text-lg">Contribute Heritage / অবদান রাখুন</h1>
            </div>
          </div>
          <Link href="/profile" onClick={preserveDraftOnNavigation} aria-label="Open profile" className="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-black text-white focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta">
            <Icon name="user" className="h-[18px] w-[18px]" />
          </Link>
        </div>
        <div aria-label="Contribution progress: step 1 of 4" className="mx-auto flex w-full max-w-[980px] gap-1.5 px-5 pb-2">
          <span className="h-1.5 flex-1 rounded-full bg-[#b12e11]" /><span className="h-1.5 flex-1 rounded-full bg-[#e1e2e4]" /><span className="h-1.5 flex-1 rounded-full bg-[#e1e2e4]" /><span className="h-1.5 flex-1 rounded-full bg-[#e1e2e4]" />
        </div>
      </header>

      <main className="mx-auto w-full max-w-[980px] px-5 pb-8 pt-4">
        <form onSubmit={submitDraft} className="space-y-4">
          <section data-draft-status aria-label="Draft status" className="flex min-h-12 items-center justify-between gap-2 rounded-2xl bg-white p-3 shadow-[0_4px_20px_-2px_rgba(17,24,39,0.04)]">
            <span className="inline-flex min-w-0 items-center gap-1 rounded-full bg-[#ffdad3] px-2.5 py-1 text-[10px] font-semibold text-[#3d0600] sm:text-[11px]"><span className="h-1.5 w-1.5 shrink-0 rounded-full bg-[#b12e11]" />Unverified Draft • খসড়া</span>
            <span className="flex shrink-0 items-center gap-1 text-[10px] text-[#61636a] sm:text-[11px]"><span className="grid h-4 w-4 place-items-center rounded-full border border-[#b12e11] text-[#b12e11]"><Icon name="check" className="h-2.5 w-2.5" /></span>{lastSaved}</span>
          </section>

          <div className="flex justify-end">
            <Link href="/my-submissions" onClick={preserveDraftOnNavigation} className="inline-flex min-h-11 items-center gap-2 rounded-xl px-3 text-xs font-semibold text-[#1b4332] hover:bg-[#e7f4ec] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#b12e11]"><Icon name="archive" className="h-4 w-4" />My Submissions<Icon name="chevron-right" className="h-4 w-4" /></Link>
          </div>
          {storageNotice ? <p role="status" className="rounded-2xl border border-[#efd6c8] bg-[#fff7f2] p-3 text-xs leading-5 text-[#67301f]">{storageNotice}</p> : null}

          <section aria-labelledby="pillar-title" className="space-y-2">
            <div className="flex items-baseline justify-between gap-3"><h2 id="pillar-title" className="text-lg font-semibold">1. Select Heritage Pillar</h2><span className="text-[10px] font-medium text-[#5f6167] sm:text-[11px]">ধাপ ১: স্তম্ভ নির্বাচন</span></div>
            <div className="grid grid-cols-3 gap-2">
              {contributionPillars.map((pillar) => {
                const selected = draft.pillar === pillar.id;
                return <button key={pillar.id} type="button" onClick={() => updateDraft("pillar", pillar.id)} aria-pressed={selected} className={`relative min-h-25 rounded-2xl p-3 text-center transition-all active:scale-95 ${selected ? "bg-white shadow-[0_8px_24px_-4px_rgba(235,87,55,0.2)]" : "bg-[#f0f2f5] opacity-80 hover:opacity-100"}`}><span className={`mx-auto grid h-10 w-10 place-items-center rounded-full ${selected ? "bg-[#b12e11] text-white" : "bg-[#e1e2e4] text-[#24272a]"}`}><Icon name={pillar.icon} className="h-[22px] w-[22px]" /></span><span className="mt-1 block text-sm font-semibold leading-5">{pillar.label}</span><span className={`block text-[10px] font-medium ${selected ? "text-[#b12e11]" : "text-[#61636a]"}`}>{pillar.labelBangla}</span>{selected ? <span className="absolute right-2 top-2 grid h-4 w-4 place-items-center rounded-full bg-[#b12e11] text-white"><Icon name="check" className="h-2.5 w-2.5" /></span> : null}</button>;
              })}
            </div>
          </section>

          <div className="grid gap-4 lg:grid-cols-2 lg:items-start">
            <section aria-labelledby="details-title" className="space-y-3 rounded-[24px] bg-white p-4 shadow-[0_4px_20px_-2px_rgba(17,24,39,0.04)] sm:p-5">
              <div className="flex items-center justify-between gap-3"><h2 id="details-title" className="text-lg font-semibold">2. Heritage Details</h2><span className="text-[11px] font-semibold text-[#b12e11]">বিবরণ ও অবস্থান</span></div>
              <div className="space-y-1.5"><label htmlFor="asset-title" className="block text-sm font-semibold">Asset Title / ঐতিহ্যবাহী নাম <span className="text-[#b12e11]">*</span></label><input ref={titleInputRef} id="asset-title" value={draft.title} onChange={(event) => updateDraft("title", event.target.value)} className="h-12 w-full rounded-2xl bg-[#f0f2f5] px-3 text-sm outline-none transition-colors focus:bg-white focus:ring-2 focus:ring-[#b12e11]/30" /><p className="text-[10px] text-[#61636a]">文 Can be entered in English or বাংলা</p></div>
              <fieldset className="space-y-2"><legend className="text-sm font-semibold">Location Context / ভৌগোলিক পরিচয় <span className="text-[#b12e11]">*</span></legend><div className="relative"><select aria-label="Upazila or region" value={draft.location} onChange={(event) => updateDraft("location", event.target.value)} className="h-12 w-full appearance-none rounded-2xl bg-[#f0f2f5] px-3 pr-10 text-sm outline-none focus:ring-2 focus:ring-[#b12e11]/30">{contributionLocations.map((location) => <option key={location.id} value={location.id}>{location.label}</option>)}</select><Icon name="chevron-down" className="pointer-events-none absolute right-3 top-1/2 h-4 w-4 -translate-y-1/2" /></div><input aria-label="Village, mauza, or local landmark" value={draft.landmark} onChange={(event) => updateDraft("landmark", event.target.value)} placeholder="Village, Mauza or Local Landmark" className="h-12 w-full rounded-2xl bg-[#f0f2f5] px-3 text-sm outline-none focus:ring-2 focus:ring-[#b12e11]/30" /><div className="flex items-center justify-between gap-2 rounded-2xl bg-[#f0f2f5] p-2"><span className="flex min-w-0 items-center gap-2"><span className="grid h-7 w-7 shrink-0 place-items-center rounded-full bg-[#ffdad3] text-[#8c1800]"><Icon name="gps" className="h-4 w-4" /></span><span className="min-w-0"><strong className="block truncate text-[10px]">25.1328° N, 92.1189° E</strong><span className="block truncate text-[9px] text-[#b12e11]">GPS Matched • High Precision</span></span></span><button type="button" onClick={() => setToast("Prototype GPS location re-detected.")} className="min-h-11 shrink-0 rounded-full bg-[#e7e8ea] px-3 text-[10px] font-semibold">Re-detect</button></div></fieldset>
              <div className="space-y-1.5"><label htmlFor="asset-description" className="block text-sm font-semibold leading-5">Description & Cultural Lore / বিবরণ ও মৌখিক ইতিহাস</label><textarea id="asset-description" rows={4} value={draft.description} onChange={(event) => updateDraft("description", event.target.value)} className="w-full resize-none rounded-2xl bg-[#f0f2f5] p-3 text-sm leading-6 outline-none focus:ring-2 focus:ring-[#b12e11]/30" /></div>
            </section>

            <section aria-labelledby="evidence-title" className="space-y-3 rounded-[24px] bg-white p-4 shadow-[0_4px_20px_-2px_rgba(17,24,39,0.04)] sm:p-5">
              <div className="flex items-center justify-between"><div><h2 id="evidence-title" className="text-lg font-semibold">3. Field Evidence</h2><p className="text-[10px] text-[#61636a]">ছবি ও অডিও সংযুক্তি</p></div><span className="rounded-full bg-[#edeef0] px-2 py-0.5 text-[10px] text-[#61636a]">{attachments.length} / 3 added</span></div>
              <button type="button" onClick={() => fileInputRef.current?.click()} className="flex min-h-31 w-full flex-col items-center justify-center rounded-2xl bg-[#f0f2f5] p-4 text-center hover:bg-[#e7e8ea]"><span className="grid h-12 w-12 place-items-center rounded-full bg-[#e1e2e4] text-[#b12e11]"><Icon name="photo-add" className="h-6 w-6" /></span><strong className="mt-2 text-sm">Tap to attach photo or field audio</strong><span className="mt-0.5 text-[10px] text-[#61636a]">Stored locally on your device only • Max 3 items</span></button>
              <input ref={fileInputRef} type="file" accept="image/*,audio/*" multiple onChange={attachFiles} className="sr-only" />
              {attachments.length ? <div data-attachment-grid className="grid grid-cols-2 gap-2">{attachments.map((attachment) => attachment.kind === "image" ? <article key={attachment.id} className="overflow-hidden rounded-2xl bg-[#edeef0] shadow-sm"><div className="relative h-28"><Image src={attachment.src ?? heritageImages.jaintapurMegaliths.src} alt="Attached field evidence preview" fill unoptimized={attachment.objectUrl} sizes="200px" className="object-cover" /><div className="absolute inset-0 bg-gradient-to-t from-black/60 via-transparent to-black/15" /><button type="button" onClick={() => removeAttachment(attachment.id)} aria-label={`Remove ${attachment.name}`} className="absolute right-2 top-2 grid h-7 w-7 place-items-center rounded-full bg-white/90 text-red-700"><Icon name="x" className="h-4 w-4" /></button><span className="absolute bottom-2 left-2 rounded-full bg-black/45 px-2 py-0.5 text-[9px] font-medium text-white">{attachment.id === "fixture-audio" ? attachment.name : <Literal>{attachment.name}</Literal>}</span></div><div className="flex items-center justify-between gap-2 bg-white p-2"><span className="truncate text-[9px] text-[#61636a]">{attachment.detail}</span><span className="shrink-0 text-[9px] font-semibold text-[#b12e11]">{attachment.sizeLabel}</span></div></article> : <article key={attachment.id} className="flex min-h-36 flex-col justify-between rounded-2xl bg-[#edeef0] p-3 shadow-sm"><div className="flex items-center justify-between gap-1"><span className="flex min-w-0 items-center gap-1.5 text-[10px] font-semibold"><Icon name="microphone" className="h-4 w-4 shrink-0 text-[#b12e11]" /><span className="truncate">{attachment.id === "fixture-audio" ? attachment.name : <Literal>{attachment.name}</Literal>}</span></span><button type="button" onClick={() => removeAttachment(attachment.id)} aria-label={`Remove ${attachment.name}`} className="grid h-7 w-7 shrink-0 place-items-center rounded-full bg-[#e1e2e4]"><Icon name="x" className="h-3.5 w-3.5" /></button></div><div data-audio-controls className="my-2 flex items-center gap-2 rounded-xl bg-white p-2"><button type="button" onClick={() => setIsPlaying((playing) => !playing)} aria-label={isPlaying ? "Pause voice note" : "Play voice note"} className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-black text-white"><Icon name="play" className={`h-4 w-4 ${isPlaying ? "animate-pulse" : ""}`} /></button><span className="flex h-5 flex-1 items-center gap-0.5">{[3,5,2,4,5,2,3,1].map((height, index) => <span key={index} className={`w-1 rounded-full ${index < 4 ? "bg-[#eb5737]" : "bg-[#ffb4a4]"}`} style={{ height: `${height * 4}px` }} />)}</span><span className="font-mono text-[9px] text-[#61636a]">{attachment.duration ?? "0:00"}</span></div><span className="truncate text-[9px] text-[#61636a]">{attachment.detail}</span></article>)}</div> : null}
            </section>
          </div>

          <section aria-labelledby="bearer-title" className="space-y-2 rounded-[24px] bg-white p-4 shadow-[0_4px_20px_-2px_rgba(17,24,39,0.04)] sm:p-5">
            <div className="flex items-start justify-between gap-3"><div className="min-w-0"><h2 id="bearer-title" className="text-lg font-semibold">4. Tradition Bearer</h2><p className="text-[10px] text-[#61636a]">প্রবীণ ও জ্ঞান-ধারকের স্বীকৃতি</p></div><button type="button" role="switch" aria-label="Include a tradition bearer" aria-checked={draft.hasTraditionBearer} onClick={() => updateDraft("hasTraditionBearer", !draft.hasTraditionBearer)} className={`relative h-6 w-11 shrink-0 overflow-hidden rounded-full transition-colors ${draft.hasTraditionBearer ? "bg-[#b12e11]" : "bg-[#e1e2e4]"}`}><span className={`absolute left-0.5 top-0.5 h-5 w-5 rounded-full bg-white shadow transition-transform ${draft.hasTraditionBearer ? "translate-x-5" : "translate-x-0"}`} /></button></div>
            <p className="text-xs leading-5 text-[#61636a]">Did a local village elder or master artisan share this lore with you? Record their name to preserve community custodianship.</p>
            {draft.hasTraditionBearer ? <div className="flex items-center gap-2 rounded-2xl bg-[#f0f2f5] px-3"><Icon name="user" className="h-5 w-5 shrink-0 text-[#b12e11]" /><label htmlFor="tradition-bearer" className="sr-only">Tradition bearer name</label><input id="tradition-bearer" value={draft.traditionBearer} onChange={(event) => updateDraft("traditionBearer", event.target.value)} className="h-11 min-w-0 flex-1 bg-transparent text-sm outline-none" /></div> : null}
          </section>

          <aside className="flex items-start gap-2 rounded-2xl bg-[#ffdad3]/55 p-3 text-[#5e1b0d]"><span className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-[#ffdad3]"><Icon name="shield" className="h-[18px] w-[18px]" /></span><div><h2 className="text-[11px] font-semibold">Verification Transparency Note</h2><p className="mt-0.5 text-[10px] leading-[17px] sm:text-xs sm:leading-5">Submissions are marked as <strong>Unverified Community Asset</strong> immediately. Archival reviews by regional historians or Department of Archaeology (DoA) curators will upgrade status to <strong>Verified Archive</strong>.</p></div></aside>

          <div className="space-y-2 pt-1">
            <button type="submit" disabled={submitState !== "idle"} className={`flex min-h-14 w-full items-center justify-center gap-2 rounded-full px-6 text-base font-semibold text-white shadow-[0_8px_24px_-4px_rgba(235,87,55,0.35)] transition-all active:scale-[0.98] ${submitState === "submitted" ? "bg-[#141b2b]" : "bg-[#fd6443] hover:bg-[#eb5737]"}`}>{submitState === "submitting" ? "Submitting Draft..." : submitState === "submitted" ? <><Icon name="check" className="h-5 w-5" /> Submitted for Curation!</> : <>Review & Submit Asset <Icon name="arrow-right" className="h-5 w-5" /></>}</button>
            <button type="button" onClick={saveDraft} className="flex min-h-12 w-full items-center justify-center gap-2 rounded-full bg-white px-5 text-sm font-semibold shadow-sm hover:bg-[#f0f2f5]"><Icon name="save" className="h-[18px] w-[18px] text-[#61636a]" />Save Offline Draft (খসড়া রাখুন)</button>
          </div>
        </form>
      </main>

      <div aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-5 z-[60] mx-auto max-w-sm rounded-2xl bg-[#141b2b] px-4 py-3 text-center text-xs font-semibold text-white shadow-xl transition-all ${toast ? "translate-y-0 opacity-100" : "translate-y-3 opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
