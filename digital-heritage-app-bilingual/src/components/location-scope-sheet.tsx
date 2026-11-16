"use client";

import { LocalizedContent } from '@/components/language-provider';
import { useEffect, useRef } from "react";
import { Icon } from "@/components/icon";
import { locationScopes, type LocationScope } from "@/lib/heritage-data";

export function LocationScopeSheet({ selectedScope, onSelect, onClose }: {
  selectedScope: LocationScope;
  onSelect: (scope: LocationScope) => void;
  onClose: () => void;
}) {
  const dialogRef = useRef<HTMLDialogElement>(null);
  const closeRef = useRef<HTMLButtonElement>(null);
  useEffect(() => {
    const dialog = dialogRef.current;
    if (!dialog) return;
    const opener = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    const previousOverflow = document.body.style.overflow;
    dialog.showModal();
    document.body.style.overflow = "hidden";
    closeRef.current?.focus({ preventScroll: true });
    return () => {
      dialog.close();
      document.body.style.overflow = previousOverflow;
      if (opener?.isConnected) opener.focus({ preventScroll: true });
    };
  }, []);
  return (
    <LocalizedContent><dialog ref={dialogRef} aria-labelledby="location-dialog-title" aria-describedby="location-dialog-note" onCancel={(event) => { event.preventDefault(); onClose(); }}
      onKeyDown={(event) => {
        if (event.key !== "Tab") return;
        const buttons = Array.from(event.currentTarget.querySelectorAll<HTMLButtonElement>("button:not([disabled])"));
        const first = buttons[0];
        const last = buttons[buttons.length - 1];
        // Avoid the native dialog's intervening document-body focus stop.
        if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last?.focus(); }
        else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first?.focus(); }
      }}
      className="fixed inset-0 m-0 h-full max-h-none w-full max-w-none bg-transparent p-0 backdrop:bg-black/45">
      <div data-location-backdrop className="flex min-h-full items-end justify-center p-3 sm:items-center" onMouseDown={(event) => { if (event.target === event.currentTarget) { event.preventDefault(); onClose(); } }}>
        <section className="max-h-[calc(100dvh-1.5rem)] w-full min-w-0 max-w-md overflow-y-auto rounded-[24px] bg-white p-5 shadow-2xl [overflow-wrap:anywhere]">
          <div className="flex items-start justify-between gap-4">
            <div className="min-w-0"><p className="text-[10px] font-bold uppercase tracking-[0.1em] text-terracotta">Sylhet pilot</p><h2 id="location-dialog-title" className="mt-1 font-serif text-xl font-bold">Choose survey scope</h2><p id="location-dialog-note" className="mt-1 text-xs leading-5 text-muted">These locations come from the supplied pilot UI fixtures.</p></div>
            <button ref={closeRef} type="button" onClick={onClose} aria-label="Close location selector" className="grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-[#f2f4f3] text-[#465049] hover:bg-[#e5e9e6]"><Icon name="x" className="h-5 w-5" /></button>
          </div>
          <div className="mt-5 grid gap-2">
            {locationScopes.map((scope) => {
              const selected = selectedScope.id === scope.id;
              return <button key={scope.id} type="button" onClick={() => onSelect(scope)} aria-pressed={selected} className={`flex min-h-14 min-w-0 items-center justify-between gap-2 rounded-xl border px-4 py-2 text-left transition-colors ${selected ? "border-heritage bg-heritage-soft text-heritage" : "border-[#e4e8e5] hover:border-[#cbd3cd] hover:bg-[#f7f9f7]"}`}><span className="min-w-0"><span className="block text-xs font-bold">{scope.area}</span><span className="mt-0.5 block text-[10px] text-[#778079]">{scope.division}</span></span>{selected ? <Icon name="check" className="h-5 w-5 shrink-0" /> : null}</button>;
            })}
          </div>
        </section>
      </div>
    </dialog></LocalizedContent>
  );
}
