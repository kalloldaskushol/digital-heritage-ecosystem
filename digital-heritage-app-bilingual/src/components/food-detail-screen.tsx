"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useState } from "react";
import { Icon } from "@/components/icon";
import { foodVaultRecords } from "@/lib/heritage-data";

const record = foodVaultRecords[0];

export function FoodDetailScreen() {
  const [toast, setToast] = useState("");

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 2500);
    return () => window.clearTimeout(timer);
  }, [toast]);

  return (
    <LocalizedContent><div className="min-h-screen overflow-x-clip bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1100px] overflow-x-clip bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-17 items-center justify-between gap-3 px-3 py-2.5 sm:px-5 lg:px-8">
            <Link href="/food" className="flex min-h-11 items-center gap-2 rounded-xl px-2 text-xs font-semibold text-[#344039] hover:bg-[#f2f4f3]"><Icon name="arrow-left" className="h-5 w-5" />Food Vault</Link>
            <span className="rounded-full bg-[#fff3d7] px-3 py-1.5 text-[10px] font-bold uppercase tracking-[0.06em] text-[#76530d]">Under Review</span>
          </div>
        </header>

        <main className="space-y-5 px-3 pb-28 pt-3 sm:px-5 md:pb-16 lg:px-8">
          <section className="grid gap-4 lg:grid-cols-[minmax(0,1.15fr)_minmax(300px,0.85fr)]">
            <div className="relative min-h-80 overflow-hidden rounded-[24px] bg-[#211d18] shadow-[0_8px_28px_rgba(33,29,24,0.14)] sm:min-h-[500px]">
              <Image src={record.image.src} alt={record.image.alt} fill priority sizes="(max-width: 1023px) 100vw, 60vw" className="object-contain" />
              <span className="absolute left-3 top-3 rounded-lg bg-[#725b0a]/95 px-2.5 py-1 font-mono text-[9px] font-semibold text-[#fff1a9] shadow-sm">{record.category}</span>
            </div>

            <article className="flex flex-col justify-between rounded-[24px] border border-[#e8ebe9] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.05)] sm:p-6">
              <div>
                <p className="font-mono text-[10px] font-semibold tracking-[0.04em] text-[#69716c]">{record.registryId}</p>
                <h1 className="mt-2 font-serif text-3xl font-bold leading-tight text-[#1b2430] sm:text-4xl">{record.title}</h1>
                <p className="mt-3 flex items-center gap-1.5 text-xs font-semibold text-[#68716b]"><Icon name="location" className="h-4 w-4 shrink-0 text-terracotta" />{record.location}</p>
                <p className="mt-5 text-sm leading-7 text-[#59635d]">{record.description}</p>
              </div>
              <div className="mt-6 rounded-2xl border border-[#efd6c8] bg-[#fff7f2] p-4 text-[#67301f]">
                <p className="text-xs font-bold">Non-authoritative prototype candidate</p>
                <p className="mt-1 text-xs leading-5">This page records what still needs investigation. It does not convert the shop into verified heritage or assert a history that the current evidence does not establish.</p>
              </div>
            </article>
          </section>

          <div className="grid gap-5 lg:grid-cols-[minmax(0,1fr)_340px]">
            <div className="space-y-5">
              <section aria-labelledby="known-title" className="rounded-[22px] border border-[#e8ebe9] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.04)]">
                <p className="text-[10px] font-bold uppercase tracking-[0.1em] text-terracotta">Candidate dossier</p>
                <h2 id="known-title" className="mt-1 font-serif text-xl font-bold">What is currently known</h2>
                <p className="mt-3 text-sm leading-7 text-[#59635d]">The selected listing identifies a business named Gopal Mishty Ghor in Sylhet city. It is included here for structured food-heritage review. The current prototype does not assert its founding date, founder, signature products, historical continuity, or cultural significance.</p>
              </section>

              <section aria-labelledby="verification-title" className="rounded-[22px] border border-[#e8ebe9] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.04)]">
                <p className="text-[10px] font-bold uppercase tracking-[0.1em] text-terracotta">Evidence checklist</p>
                <h2 id="verification-title" className="mt-1 font-serif text-xl font-bold">Verification still needed</h2>
                <ul className="mt-4 grid gap-2.5">
                  {record.verificationNeeded.map((item) => (
                    <li key={item} className="flex items-start gap-3 rounded-xl bg-[#f7f8f7] px-3 py-3 text-xs leading-5 text-[#4f5953]"><span className="mt-0.5 grid h-5 w-5 shrink-0 place-items-center rounded-full bg-[#fff3d7] text-[#76530d]"><Icon name="check" className="h-3 w-3" /></span>{item}</li>
                  ))}
                </ul>
              </section>
            </div>

            <aside className="space-y-5">
              <section aria-labelledby="source-title" className="rounded-[22px] border border-[#e8ebe9] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.04)]">
                <p className="text-[10px] font-bold uppercase tracking-[0.1em] text-terracotta">Sources & verification</p>
                <h2 id="source-title" className="mt-1 font-serif text-xl font-bold">Current reference</h2>
                <a href={record.source.url} target="_blank" rel="noreferrer" className="mt-4 flex min-h-12 items-center justify-between gap-3 rounded-xl border border-[#e0e4e1] bg-[#fafbfa] px-4 text-xs font-bold text-[#28312c] hover:bg-[#f1f4f2]"><span>{record.source.label}</span><Icon name="arrow-right" className="h-4 w-4 shrink-0" /></a>
                <dl className="mt-4 space-y-3 text-xs">
                  <div><dt className="font-semibold text-[#69716c]">Google Place ID</dt><dd className="mt-1 break-all font-mono text-[10px] text-[#303a34]">{record.googlePlaceId}</dd></div>
                  <div><dt className="font-semibold text-[#69716c]">Verification status</dt><dd className="mt-1 font-semibold text-[#76530d]">Under Review</dd></div>
                </dl>
              </section>

              <section className="rounded-[22px] bg-heritage p-5 text-white">
                <p className="text-[10px] font-bold uppercase tracking-[0.1em] text-[#f09a77]">Community evidence</p>
                <h2 className="mt-1 font-serif text-xl font-bold">Know this history?</h2>
                <p className="mt-2 text-xs leading-5 text-[#e8f2ec]">Submit a source, interview lead, or field note for later review. Nothing is published automatically.</p>
                <Link href="/add?mode=report" className="mt-4 flex min-h-12 items-center justify-center gap-2 rounded-xl bg-terracotta px-4 text-xs font-bold text-white hover:bg-[#d94729]">Suggest Evidence <Icon name="arrow-right" className="h-4 w-4" /></Link>
              </section>
            </aside>
          </div>
        </main>

        <div className="fixed inset-x-0 bottom-0 z-30 border-t border-[#e1e5e2] bg-white/96 p-2.5 shadow-[0_-8px_24px_rgba(27,67,50,0.08)] backdrop-blur-md md:sticky md:mx-auto md:max-w-[1100px]">
          <div className="mx-auto flex max-w-xl gap-2">
            <Link href="/add?mode=report" className="flex min-h-12 flex-1 items-center justify-center gap-2 rounded-xl border border-[#dce2de] bg-white px-3 text-xs font-bold text-[#303a34]"><Icon name="edit" className="h-4 w-4" />Report Evidence</Link>
            <button type="button" onClick={() => setToast("Directions remain deferred until the map phase.")} className="flex min-h-12 flex-1 items-center justify-center gap-2 rounded-xl bg-[#6d4316] px-3 text-xs font-bold text-white"><Icon name="route" className="h-4 w-4" />Directions</button>
          </div>
        </div>
      </div>

      <div aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-20 z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs font-semibold text-white shadow-xl transition-all duration-200 ${toast ? "translate-y-0 opacity-100" : "translate-y-3 opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
