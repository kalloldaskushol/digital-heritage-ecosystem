"use client";

import { LocalizedContent, Literal } from '@/components/language-provider';
import Link from "next/link";
import { useEffect, useRef, useState, useSyncExternalStore, type KeyboardEvent, type ReactNode } from "react";
import { AdminWorkspaceChrome, adminDeferredMessage, adminFocus } from "@/components/admin-workspace-chrome";
import { Icon, type IconName } from "@/components/icon";
import type { ReviewQueueSample } from "@/lib/review-queue-preview";
import { decisionFeedbackError, reviewChecklist, reviewDecisions, type ReviewDecision, type ReviewDecisionPreview } from "@/lib/submission-review-preview";

const queueHref = "/admin/review-queue?preview=samples";
const panel = "min-w-0 rounded-xl border border-[#e5e8ee] bg-white p-4 shadow-[0_2px_6px_rgba(27,67,50,0.03)] sm:p-5 lg:p-6";
const titleClass = "font-serif text-xl font-semibold leading-7 text-heritage-deep";
const noteClass = "font-mono text-[10px] uppercase leading-5 tracking-wide text-[#59615c]";
const pillarIcons: Record<ReviewQueueSample["pillar"], IconName> = { Places: "building", Food: "bowl", Culture: "community" };
const subscribe = () => () => {};
const clientReady = () => true;
const serverReady = () => false;
type Overlay = { kind: "decision"; decision: ReviewDecision } | { kind: "evidence"; media: "Photo" | "Audio" };

function ReviewDialog({ title, children, onClose }: { title: string; children: ReactNode; onClose: () => void }) {
  const dialogRef = useRef<HTMLDialogElement>(null);
  const closeRef = useRef<HTMLButtonElement>(null);
  useEffect(() => {
    const dialog = dialogRef.current!;
    const opener = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    const overflowBefore = document.body.style.overflow;
    dialog.showModal();
    document.body.style.overflow = "hidden";
    closeRef.current?.focus();
    return () => {
      dialog.close();
      document.body.style.overflow = overflowBefore;
      if (opener?.isConnected) opener.focus({ preventScroll: true });
    };
  }, []);
  const keepFocus = (event: KeyboardEvent<HTMLDialogElement>) => {
    if (event.key !== "Tab") return;
    const controls = Array.from(dialogRef.current!.querySelectorAll<HTMLElement>('button:not(:disabled), a[href]'));
    const first = controls[0], last = controls.at(-1);
    if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last?.focus(); }
    else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first?.focus(); }
  };
  return <LocalizedContent><dialog ref={dialogRef} aria-modal="true" aria-labelledby="review-dialog-title" aria-describedby="review-dialog-note" onKeyDown={keepFocus} onCancel={(event) => { event.preventDefault(); onClose(); }} onClick={(event) => {
    if (event.target !== event.currentTarget) return;
    const rect = event.currentTarget.getBoundingClientRect();
    if (event.clientX < rect.left || event.clientX > rect.right || event.clientY < rect.top || event.clientY > rect.bottom) onClose();
  }} className="fixed inset-0 m-auto max-h-[90dvh] w-[calc(100%_-_2rem)] max-w-lg overflow-y-auto rounded-2xl border-0 bg-parchment p-0 text-ink shadow-2xl [overflow-wrap:anywhere] backdrop:bg-[#11231b]/50 backdrop:backdrop-blur-sm">
    <div className="flex min-w-0 items-start justify-between gap-3 border-b border-[#e5e8ee] px-4 py-3 sm:px-5"><div className="min-w-0"><p className={noteClass}>Local preview only</p><h2 id="review-dialog-title" className={`mt-1 ${titleClass}`}>{title}</h2></div><button ref={closeRef} type="button" aria-label="Close preview dialog" onClick={onClose} className={`grid h-12 w-12 shrink-0 place-items-center rounded-lg bg-white text-heritage ${adminFocus}`}><Icon name="x" className="h-5 w-5" /></button></div>
    <div className="space-y-4 p-4 sm:p-5">{children}</div>
  </dialog></LocalizedContent>;
}

function SummaryFields({ sample, status }: { sample: ReviewQueueSample; status: string }) {
  return <LocalizedContent><dl className="grid min-w-0 grid-cols-2 gap-2 lg:grid-cols-4">{[
    { label: "Pillar", value: sample.pillar, icon: pillarIcons[sample.pillar] },
    { label: "Location", value: sample.location, icon: "location" as const },
    { label: "Status", value: `${status} — Preview`, icon: "eye" as const },
    { label: "Scope", value: "No scope assigned", icon: "lock" as const },
  ].map((item) => <div key={item.label} className="min-w-0 rounded-lg bg-[#eef2ff] p-3"><dt className={noteClass}>{item.label}</dt><dd className="mt-1 flex items-start gap-1.5 text-xs font-semibold leading-6 text-heritage"><Icon name={item.icon} className="mt-1 h-4 w-4 shrink-0" /><span className="min-w-0">{item.value}</span></dd></div>)}</dl></LocalizedContent>;
}

export function SubmissionReviewScreen({ sample }: { sample: ReviewQueueSample }) {
  const ready = useSyncExternalStore(subscribe, clientReady, serverReady);
  const [checks, setChecks] = useState<boolean[]>(reviewChecklist.map(() => false));
  const [feedback, setFeedback] = useState("");
  const [error, setError] = useState("");
  const [workspaceFeedback, setWorkspaceFeedback] = useState("");
  const [overlay, setOverlay] = useState<Overlay | null>(null);
  const [result, setResult] = useState<ReviewDecisionPreview | null>(null);
  const feedbackRef = useRef<HTMLTextAreaElement>(null);
  const resultTitleRef = useRef<HTMLHeadingElement>(null);
  const reviewTitleRef = useRef<HTMLHeadingElement>(null);
  const noteId = "submission-preview-note";
  useEffect(() => { if (result) resultTitleRef.current?.focus(); }, [result]);

  const requestDecision = (decision: ReviewDecision) => {
    const message = decisionFeedbackError(decision, feedback);
    setError(message);
    if (message) {
      feedbackRef.current?.focus({ preventScroll: true });
      requestAnimationFrame(() => {
        const top = feedbackRef.current?.getBoundingClientRect().top;
        if (top !== undefined) window.scrollBy({ top: top - (document.querySelector("header")?.getBoundingClientRect().bottom ?? 0) - 16, behavior: "instant" });
      });
      return;
    }
    setOverlay({ kind: "decision", decision });
  };
  const confirmDecision = (decision: ReviewDecision) => {
    // In-memory snapshot only. No fetch, submission API, storage, status mutation or audit record.
    setResult({ decision, feedback: feedback.trim(), checks: [...checks], purpose: "ILLUSTRATIVE_WORKFLOW_ONLY" });
    setOverlay(null);
    setWorkspaceFeedback("");
    window.scrollTo({ top: 0, behavior: "instant" });
  };
  const editPreview = () => { setResult(null); requestAnimationFrame(() => reviewTitleRef.current?.focus()); };

  return <LocalizedContent><div data-submission-review-screen data-admin-workspace-screen className="min-h-screen bg-[#edf0f5] [overflow-wrap:anywhere]">
    <div className="relative mx-auto min-h-screen max-w-[1440px] bg-parchment lg:pl-60">
      <AdminWorkspaceChrome active="Review Queue" skipLabel="Skip to submission review content" onDeferred={(label) => setWorkspaceFeedback(adminDeferredMessage(label))} />
      <main id="admin-main" tabIndex={-1} className="min-w-0 space-y-4 px-3 py-3 outline-none sm:space-y-5 sm:px-5 sm:py-5 lg:space-y-6 lg:px-7 lg:py-6">
        <Link href={queueHref} className={`inline-flex min-h-12 items-center gap-2 rounded-lg text-xs font-semibold leading-6 text-heritage ${adminFocus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" />Back to Review Queue</Link>
        <section aria-labelledby={result ? "review-result-title" : "submission-review-title"} className={`${panel} border-t-[3px] border-t-[#a23e18]`}>
          <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1"><h1 ref={result ? resultTitleRef : reviewTitleRef} tabIndex={-1} id={result ? "review-result-title" : "submission-review-title"} className="min-w-0 font-serif text-[24px] font-semibold leading-8 text-heritage-deep outline-none lg:text-[28px] lg:leading-9">{result ? "Submission Review: Decision Result" : "Submission Review"}</h1><p lang="bn" className="font-bangla text-base leading-7 text-[#a23e18]">{result ? "অবদান পর্যালোচনা: সিদ্ধান্তের ফলাফল" : "অবদান পর্যালোচনা"}</p></div>
          <p className="mt-2 max-w-3xl text-xs leading-6 text-[#414844] sm:text-sm">{result ? "Review your selected action and feedback in this local demonstration." : "Inspect contribution details and supporting evidence before making a review decision."}</p>
          {!result && <aside id={noteId} className="mt-4 flex items-start gap-2.5 rounded-lg bg-[#e6edfc] p-3 text-xs leading-6 text-[#414844]"><Icon name="shield" className="mt-1 h-5 w-5 shrink-0 text-[#a23e18]" /><div className="min-w-0"><p className="font-semibold text-heritage">Sample contribution — preview only.</p><p>No live submission, assigned permissions or administrative decisions are connected.</p></div></aside>}
        </section>
        <div role="status" aria-label="Workspace feedback" aria-live="polite" aria-atomic="true" className={workspaceFeedback ? "rounded-xl border border-[#d0dfd5] bg-[#eaf1ed] p-4 text-xs leading-6 text-heritage" : "sr-only"}>{workspaceFeedback}</div>

        {result ? <>
          <section aria-labelledby="decision-preview-title" className="min-w-0 rounded-xl bg-[#e6edfc] p-4 sm:p-5 lg:p-6"><div className="flex items-start gap-3"><span aria-hidden="true" className="grid h-12 w-12 shrink-0 place-items-center rounded-xl bg-[#ffdbcf] text-[#a23e18]"><Icon name="eye" className="h-6 w-6" /></span><div className="min-w-0"><p className={noteClass}>Local demonstration</p><h2 id="decision-preview-title" className={`mt-1 ${titleClass}`}>Decision preview only. Nothing was sent to a server or published.</h2><p className="mt-3 text-xs leading-6 text-[#414844]">Administrative and publication actions are not connected. This preview is held in memory only and disappears when you reload or leave this screen.</p></div></div></section>
          <div className="grid min-w-0 items-start gap-4 lg:grid-cols-[minmax(0,3fr)_minmax(0,2fr)] lg:gap-5">
            <section aria-labelledby="decision-summary-title" className={`${panel} space-y-4`}><div className="flex flex-wrap items-center justify-between gap-2"><h2 id="decision-summary-title" className={titleClass}>Decision Summary</h2><span className="rounded-md bg-[#dde9e0] px-2 py-1 font-mono text-[10px] leading-5 text-heritage">Preview only</span></div><div className="rounded-lg bg-heritage-deep p-4 text-white"><p className="font-mono text-[10px] uppercase leading-5 text-[#a5d0b9]">Selected action</p><p className="mt-2 font-serif text-xl font-semibold leading-8">{reviewDecisions[result.decision].status} — Preview</p><p className="mt-2 text-xs leading-6 text-[#c1ecd4]">Approval does not mean publication.</p></div><h3 className={titleClass}>{sample.title}</h3><SummaryFields sample={sample} status={reviewDecisions[result.decision].status} /><div className="rounded-lg bg-[#eef2ff] p-4"><h3 className={noteClass}>Reviewer Feedback</h3><p className="mt-2 whitespace-pre-wrap text-xs leading-6 text-[#414844]"><Literal fallback="No reviewer feedback entered.">{result.feedback}</Literal></p></div><p className="flex items-start gap-2 rounded-lg bg-[#fff2ec] p-3 text-xs leading-6 text-[#822801]"><Icon name="shield" className="mt-1 h-4 w-4 shrink-0" /><span>No queue status, citizen submission, heritage record or permission was changed.</span></p></section>
            <section aria-labelledby="result-checklist-title" className={`${panel} space-y-3`}><h2 id="result-checklist-title" className={titleClass}>Review Checklist</h2><p className="font-mono text-[10px] leading-6 text-[#59615c]">{result.checks.filter(Boolean).length} of {reviewChecklist.length} checks selected in this preview</p><ul className="space-y-3">{reviewChecklist.map((text, index) => <li key={text} className="flex items-start gap-2 text-xs leading-6 text-[#414844]"><Icon name={result.checks[index] ? "check" : "x"} className={`mt-1 h-4 w-4 shrink-0 ${result.checks[index] ? "text-heritage" : "text-[#59615c]"}`} /><span className="min-w-0"><span className="sr-only">{result.checks[index] ? "Selected: " : "Not selected: "}</span>{text}</span></li>)}</ul><p className="rounded-lg bg-[#eef2ff] p-3 text-xs leading-6 text-[#414844]">These checks do not establish official verification. No real evidence attachments were available in this example.</p></section>
          </div>
          <div className="flex flex-col gap-2 sm:flex-row sm:flex-wrap"><Link href={queueHref} className={`flex min-h-12 items-center justify-center gap-2 rounded-lg bg-heritage-deep px-4 py-3 text-xs font-semibold leading-6 text-white ${adminFocus}`}><Icon name="check" className="h-4 w-4 shrink-0" />Return to Review Queue</Link><Link href="/admin" className={`flex min-h-12 items-center justify-center gap-2 rounded-lg bg-[#e0e8fc] px-4 py-3 text-xs font-semibold leading-6 text-heritage ${adminFocus}`}><Icon name="dashboard" className="h-4 w-4 shrink-0" />Back to Admin Dashboard</Link><button type="button" onClick={editPreview} className={`min-h-12 rounded-lg px-4 py-3 text-xs font-semibold leading-6 text-heritage ${adminFocus}`}>Edit decision preview</button></div>
        </> : <>
          <section aria-labelledby="contribution-summary-title" className={`${panel} space-y-4`}><div className="flex flex-wrap items-center justify-between gap-2"><p className={noteClass}>Overview</p><span className="rounded-md bg-[#e6edfc] px-2 py-1 font-mono text-[10px] leading-5 text-heritage">Preview only</span></div><h2 id="contribution-summary-title" className={titleClass}>{sample.title}</h2><div aria-hidden="true" className="heritage-rule h-0.5 w-12" /><SummaryFields sample={sample} status={sample.status} /></section>
          <div className="grid min-w-0 items-start gap-4 lg:grid-cols-[minmax(0,3fr)_minmax(0,2fr)] lg:gap-5">
            <div className="min-w-0 space-y-4 sm:space-y-5">
              <section aria-labelledby="submitted-details-title" className={`${panel} space-y-4`}><h2 id="submitted-details-title" className={`flex items-start gap-2 ${titleClass}`}><Icon name="book-open" className="mt-1 h-5 w-5 shrink-0" /><span>Submitted Details</span></h2><div className="space-y-1"><h3 className={noteClass}>Sample Description</h3><p className="rounded-lg bg-[#eef2ff] p-4 text-xs leading-6 text-[#414844]">{sample.description} This example does not establish a factual heritage claim.</p></div><dl className="grid min-w-0 gap-3 sm:grid-cols-2"><div className="min-w-0 rounded-lg bg-[#eef2ff] p-3"><dt className={noteClass}>Location Information</dt><dd className="mt-1 text-xs leading-6 text-ink">{sample.location}</dd><dd className="mt-1 text-xs leading-6 text-[#59615c]">Regional placeholder. No exact site, upazila or coordinates supplied.</dd></div><div className="min-w-0 rounded-lg bg-[#eef2ff] p-3"><dt className={noteClass}>Tradition Bearer</dt><dd className="mt-1 text-xs italic leading-6 text-[#414844]">Not provided</dd></div></dl></section>
              <section aria-labelledby="supporting-evidence-title" className={`${panel} space-y-4`}><div className="flex flex-wrap items-center justify-between gap-2"><h2 id="supporting-evidence-title" className={`flex items-start gap-2 ${titleClass}`}><Icon name="gallery" className="mt-1 h-5 w-5 shrink-0" /><span>Supporting Evidence</span></h2><span className="rounded-md bg-[#e0e8fc] px-2 py-1 font-mono text-[10px] leading-5 text-[#414844]">2 placeholders</span></div><p className="rounded-lg bg-[#e6edfc] p-3 text-xs leading-6 text-[#414844]">No real photo or audio is attached. These placeholders demonstrate the evidence interface only.</p><div className="grid min-w-0 gap-3 xl:grid-cols-2">{(["Photo", "Audio"] as const).map((media) => <div key={media} className="flex min-w-0 flex-col gap-3 rounded-xl bg-[#eef2ff] p-4"><div className="flex items-start gap-3 xl:flex-col"><span aria-hidden="true" className="grid h-12 w-12 shrink-0 place-items-center rounded-xl bg-[#dfe8fc] text-heritage"><Icon name={media === "Photo" ? "camera" : "microphone"} className="h-6 w-6" /></span><div className="min-w-0"><h3 className="text-xs font-semibold leading-6 text-ink">Sample evidence placeholder — {media}</h3><p className="mt-1 font-mono text-[10px] leading-5 text-[#59615c]">Preview only · No attached file</p></div></div><button type="button" onClick={() => setOverlay({ kind: "evidence", media })} className={`mt-auto flex min-h-12 items-center justify-center gap-2 rounded-lg bg-[#dfe8fc] px-3 py-3 text-xs font-semibold leading-6 text-heritage ${adminFocus}`}><Icon name={media === "Photo" ? "eye" : "audio-wave"} className="h-4 w-4 shrink-0" /><span>{media === "Photo" ? "View Evidence Details" : "Inspect Audio Metadata"}</span></button></div>)}</div></section>
            </div>
            <div className="min-w-0 space-y-4 sm:space-y-5">
              <section aria-labelledby="review-checklist-title" className={`${panel} space-y-3`}><h2 id="review-checklist-title" className={`flex items-start gap-2 ${titleClass}`}><Icon name="check" className="mt-1 h-5 w-5 shrink-0" /><span>Review Checklist</span></h2><p id="checklist-note" className="rounded-lg bg-[#eef2ff] p-3 text-xs leading-6 text-[#414844]">These checks do not establish official verification. Selections are optional in this preview.</p><fieldset aria-describedby="checklist-note" className="min-w-0 space-y-2"><legend className="sr-only">Review considerations</legend>{reviewChecklist.map((text, index) => <label key={text} className="flex min-h-12 cursor-pointer items-start gap-3 rounded-lg py-2 text-xs leading-6 text-[#414844] hover:bg-[#f8f9ff]"><input type="checkbox" checked={checks[index]} onChange={(event) => setChecks((current) => current.map((checked, itemIndex) => itemIndex === index ? event.target.checked : checked))} className={`mt-1 h-5 w-5 shrink-0 accent-[#1b4332] ${adminFocus}`} /><span className="min-w-0">{text}</span></label>)}</fieldset></section>
              <section aria-labelledby="reviewer-feedback-title" className={`${panel} space-y-3`}><h2 id="reviewer-feedback-title" className={`flex items-start gap-2 ${titleClass}`}><Icon name="edit" className="mt-1 h-5 w-5 shrink-0" /><span>Reviewer Feedback</span></h2><label htmlFor="review-feedback" className={`block ${noteClass}`}>Review Notes</label><textarea ref={feedbackRef} id="review-feedback" value={feedback} onChange={(event) => { setFeedback(event.target.value); if (error) setError(""); }} aria-invalid={!!error} aria-describedby={`feedback-guidance${error ? " feedback-error" : ""}`} placeholder="Enter observations, required revisions, or reasons for your decision…" rows={5} className={`min-h-36 w-full min-w-0 resize-y rounded-lg border ${error ? "border-[#ba1a1a]" : "border-transparent"} bg-[#eef2ff] p-3 font-sans text-sm leading-6 text-ink placeholder:text-[#59615c] ${adminFocus}`} /><p id="feedback-guidance" className="text-xs leading-6 text-[#a23e18]">A reason is required when requesting changes or rejecting a contribution.</p>{error && <p id="feedback-error" role="alert" className="rounded-lg bg-[#ffdad6] p-3 text-xs font-semibold leading-6 text-[#93000a]">{error}</p>}</section>
              <section aria-labelledby="review-actions-title" className={`${panel} space-y-3`}><h2 id="review-actions-title" className={titleClass}>Decision Actions</h2><p className="rounded-lg bg-[#e6edfc] p-3 text-xs leading-6 text-[#414844]">Approval does not mean publication. These actions open a local confirmation preview only.</p>{!ready && <p className="rounded-lg bg-[#ffdad6] p-3 text-xs leading-6 text-[#93000a]">JavaScript is needed for the local preview. No decision can be submitted from this page.</p>}<div className="space-y-2">{(Object.keys(reviewDecisions) as ReviewDecision[]).map((decision) => <button key={decision} type="button" disabled={!ready} aria-describedby={noteId} onClick={() => requestDecision(decision)} className={`flex min-h-12 w-full min-w-0 items-center justify-center gap-2 rounded-lg px-3 py-3 text-xs font-semibold leading-6 disabled:cursor-not-allowed disabled:opacity-60 ${reviewDecisions[decision].color} ${adminFocus}`}><Icon name={reviewDecisions[decision].icon} className="h-5 w-5 shrink-0" /><span>{reviewDecisions[decision].action}</span></button>)}</div></section>
            </div>
          </div>
        </>}
        <p className="px-2 py-3 text-center font-mono text-[10px] leading-6 text-[#414844]">Local prototype — no administrative changes are sent to a server.</p>
      </main>
    </div>
    {overlay && <ReviewDialog title={overlay.kind === "decision" ? `Confirm preview: ${reviewDecisions[overlay.decision].action}` : `${overlay.media} evidence placeholder`} onClose={() => setOverlay(null)}>
      <p id="review-dialog-note" className="rounded-lg bg-[#e6edfc] p-3 text-xs leading-6 text-[#414844]">{overlay.kind === "decision" ? "This is a decision preview only. Nothing will be sent to a server or published. No live status or permission will change." : "No real attachment exists. This dialog demonstrates evidence inspection only."}</p>
      {overlay.kind === "decision" ? <><h3 className={titleClass}>{sample.title}</h3><p className="text-xs leading-6 text-[#414844]">Selected action: <strong>{reviewDecisions[overlay.decision].action}</strong></p><div className="rounded-lg bg-white p-3"><h3 className={noteClass}>Your Feedback</h3><p className="mt-2 whitespace-pre-wrap text-xs leading-6 text-[#414844]"><Literal fallback="No reviewer feedback entered.">{feedback.trim()}</Literal></p></div><p className="text-xs leading-6 text-[#414844]">Approval does not mean publication.</p><div className="flex flex-col gap-2 sm:flex-row"><button type="button" onClick={() => setOverlay(null)} className={`min-h-12 flex-1 rounded-lg bg-[#e0e8fc] px-4 py-3 text-xs font-semibold leading-6 text-heritage ${adminFocus}`}>Cancel</button><button type="button" onClick={() => confirmDecision(overlay.decision)} className={`min-h-12 flex-1 rounded-lg bg-heritage px-4 py-3 text-xs font-semibold leading-6 text-white ${adminFocus}`}>Confirm Decision Preview</button></div></> : <><span aria-hidden="true" className="mx-auto grid h-20 w-20 place-items-center rounded-2xl bg-[#dfe8fc] text-heritage"><Icon name={overlay.media === "Photo" ? "camera" : "microphone"} className="h-9 w-9" /></span><dl className="space-y-3 text-xs leading-6 text-[#414844]"><div><dt className="font-semibold text-heritage">Type</dt><dd>{overlay.media} placeholder</dd></div><div><dt className="font-semibold text-heritage">File and metadata</dt><dd>Not supplied. No filename, duration, size, coordinates or documentary image is available.</dd></div></dl><button type="button" onClick={() => setOverlay(null)} className={`min-h-12 w-full rounded-lg bg-[#e0e8fc] px-4 py-3 text-xs font-semibold leading-6 text-heritage ${adminFocus}`}>Close Evidence Preview</button></>}
    </ReviewDialog>}
  </div></LocalizedContent>;
}

export function UnavailableSubmissionReviewScreen() {
  const [feedback, setFeedback] = useState("");
  return <LocalizedContent><div data-submission-review-screen data-admin-workspace-screen className="min-h-screen bg-[#edf0f5] [overflow-wrap:anywhere]"><div className="relative mx-auto min-h-screen max-w-[1440px] bg-parchment lg:pl-60"><AdminWorkspaceChrome active="Review Queue" skipLabel="Skip to submission review content" onDeferred={(label) => setFeedback(adminDeferredMessage(label))} /><main id="admin-main" tabIndex={-1} className="min-w-0 space-y-4 px-3 py-5 outline-none sm:px-5 lg:px-7"><section className={`${panel} space-y-3`}><h1 className={titleClass}>Sample contribution not available</h1><p className="text-xs leading-6 text-[#414844]">This local prototype only provides the three illustrative contributions in the sample queue. No live submission was found or changed.</p><Link href={queueHref} className={`inline-flex min-h-12 items-center gap-2 rounded-lg bg-[#e0e8fc] px-4 py-3 text-xs font-semibold leading-6 text-heritage ${adminFocus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" />Back to Review Queue</Link></section><p role="status" aria-label="Workspace feedback" aria-live="polite" className="text-xs leading-6 text-heritage">{feedback}</p></main></div></div></LocalizedContent>;
}
