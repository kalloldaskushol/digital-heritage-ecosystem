"use client";

import { LocalizedContent } from '@/components/language-provider';
import { useEffect, useRef, type KeyboardEvent, type ReactNode } from "react";
import { AdminWorkspaceChrome, adminDeferredMessage, adminFocus } from "@/components/admin-workspace-chrome";
import { Icon, type IconName } from "@/components/icon";
import type { ContentStatus, RecordPillar } from "@/lib/admin-heritage-records";

export const recordsPanel = "min-w-0 rounded-xl border border-[#e5e8ee] bg-white p-4 shadow-[0_2px_6px_rgba(27,67,50,0.03)] sm:p-5 lg:p-6";
export const recordsHeading = "font-serif text-xl font-semibold leading-7 text-heritage-deep";
export const recordsMeta = "font-mono text-[10px] uppercase leading-5 tracking-wide text-[#59615c]";
export const recordPillarIcons: Record<RecordPillar, IconName> = { Places: "building", Food: "bowl", Culture: "community" };
export function AdminRecordsFrame({ children, feedback, onFeedback, editing = false }: { children: ReactNode; feedback: string; onFeedback: (value: string) => void; editing?: boolean }) {
  // Feedback must be visible even when a deferred action is selected far down the directory.
  useEffect(() => { if (feedback) window.scrollTo({ top: 0, behavior: "instant" }); }, [feedback]);
  return <LocalizedContent><div data-admin-records-screen data-admin-workspace-screen className="min-h-screen bg-[#edf0f5] [overflow-wrap:anywhere]"><div className="relative mx-auto min-h-screen max-w-[1440px] bg-parchment lg:pl-60"><AdminWorkspaceChrome active="Heritage Records" skipLabel="Skip to heritage records content" onDeferred={(label) => onFeedback(adminDeferredMessage(label))} /><main id="admin-main" tabIndex={-1} className={`min-w-0 space-y-4 px-3 py-3 outline-none sm:space-y-5 sm:px-5 sm:py-5 lg:space-y-6 lg:px-7 lg:py-6 ${editing ? "pb-40 sm:pb-40 lg:pb-6" : ""}`}><div role="status" aria-label="Workspace feedback" aria-live="polite" aria-atomic="true" className={feedback ? "rounded-xl bg-[#eaf1ed] p-4 text-xs leading-6 text-heritage" : "sr-only"}>{feedback}</div>{children}<p className="px-2 py-3 text-center font-mono text-[10px] leading-6 text-[#414844]">Local prototype — no administrative changes are sent to a server.</p></main></div></div></LocalizedContent>;
}
export function ContentStatusBadge({ status }: { status: ContentStatus }) {
  return <LocalizedContent><span className={`inline-flex max-w-full items-start gap-1.5 rounded-lg px-2.5 py-1 text-[11px] leading-5 ${status === "Source Reviewed" ? "bg-[#c1ecd4] text-heritage-deep" : "bg-[#ffdbcf] text-[#822801]"}`}><span aria-hidden="true" className="mt-2 h-1 w-1 shrink-0 rounded-full bg-current" /><span>{status}</span></span></LocalizedContent>;
}
export function RecordPillarBadge({ pillar }: { pillar: RecordPillar }) {
  return <LocalizedContent><span className="inline-flex max-w-full items-start gap-1.5 rounded bg-[#e0e8fc] px-2 py-1 text-[11px] leading-5 text-heritage"><Icon name={recordPillarIcons[pillar]} className="mt-0.5 h-4 w-4 shrink-0" /><span>{pillar}</span></span></LocalizedContent>;
}
export function RecordPreviewDialog({ children, onClose }: { children: ReactNode; onClose: () => void }) {
  const ref = useRef<HTMLDialogElement>(null);
  const close = useRef<HTMLButtonElement>(null);
  useEffect(() => {
    const dialog = ref.current!;
    const opener = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    const previousOverflow = document.body.style.overflow;
    dialog.showModal(); document.body.style.overflow = "hidden"; close.current?.focus();
    return () => { dialog.close(); document.body.style.overflow = previousOverflow; if (opener?.isConnected) opener.focus({ preventScroll: true }); };
  }, []);
  const trap = (event: KeyboardEvent<HTMLDialogElement>) => {
    if (event.key !== "Tab") return;
    const buttons = [...ref.current!.querySelectorAll<HTMLButtonElement>("button:not(:disabled)")];
    if (event.shiftKey && document.activeElement === buttons[0]) { event.preventDefault(); buttons.at(-1)?.focus(); }
    else if (!event.shiftKey && document.activeElement === buttons.at(-1)) { event.preventDefault(); buttons[0]?.focus(); }
  };
  return <LocalizedContent><dialog ref={ref} aria-labelledby="record-preview-dialog-title" aria-describedby="record-preview-dialog-note" aria-modal="true" onKeyDown={trap} onCancel={(event) => { event.preventDefault(); onClose(); }} onClick={(event) => {
    if (event.target !== event.currentTarget) return;
    const rect = event.currentTarget.getBoundingClientRect();
    if (event.clientX < rect.left || event.clientX > rect.right || event.clientY < rect.top || event.clientY > rect.bottom) onClose();
  }} className="fixed inset-0 m-auto max-h-[90dvh] w-[calc(100%_-_2rem)] max-w-2xl overflow-y-auto rounded-2xl border-0 bg-parchment p-0 text-ink shadow-2xl [overflow-wrap:anywhere] backdrop:bg-[#11231b]/50 backdrop:backdrop-blur-sm"><div className="flex items-start justify-between gap-3 border-b border-[#e5e8ee] p-4 sm:p-5"><div className="min-w-0"><p className={recordsMeta}>Local preview only</p><h2 id="record-preview-dialog-title" className={`mt-1 ${recordsHeading}`}>Preview Proposed Changes</h2></div><button ref={close} type="button" aria-label="Close changes preview" onClick={onClose} className={`grid h-12 w-12 shrink-0 place-items-center rounded-lg bg-white text-heritage ${adminFocus}`}><Icon name="x" className="h-5 w-5" /></button></div><div className="space-y-4 p-4 sm:p-5">{children}</div></dialog></LocalizedContent>;
}
