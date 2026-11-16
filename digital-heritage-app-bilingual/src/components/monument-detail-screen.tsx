"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useState } from "react";
import { Icon } from "@/components/icon";
import {
  prithimpashaMonumentRecord,
  type MonumentDetailRecord,
} from "@/lib/heritage-data";

function DossierCard({
  title,
  children,
  className = "",
}: {
  title: string;
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <LocalizedContent><section className={`min-w-0 rounded-[22px] border border-[#e8ebe9] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.05)] ${className}`}>
      <h2 className="font-serif text-xl font-bold text-heritage">{title}</h2>
      {children}
    </section></LocalizedContent>
  );
}

export function MonumentDetailScreen({
  record = prithimpashaMonumentRecord,
}: {
  record?: MonumentDetailRecord;
}) {
  const [toast, setToast] = useState("");

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 2400);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const copyCoordinates = async () => {
    if (!record.coordinateValue) return;
    try {
      await navigator.clipboard.writeText(record.coordinateValue);
      setToast(`Coordinates copied: ${record.coordinates}`);
    } catch {
      setToast(`Coordinates: ${record.coordinates}`);
    }
  };

  const notifyComingSoon = (label: string) => {
    setToast(`${label} will be available in a later build step.`);
  };

  return (
    <LocalizedContent><div data-monument-screen className="min-h-screen overflow-x-clip bg-[#edf0f5] [overflow-wrap:anywhere]">
      <div className="mx-auto min-h-screen w-full max-w-[1180px] overflow-x-clip bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-16 items-center justify-between gap-3 px-3 sm:px-5 lg:px-8">
            <div className="flex min-w-0 items-center gap-1.5">
              <Link href="/places" aria-label="Back to Places Vault" className="grid h-11 w-11 shrink-0 place-items-center rounded-xl text-[#1b2430] hover:bg-[#f1f4f2]">
                <Icon name="arrow-left" className="h-6 w-6" />
              </Link>
              <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={32} height={32} className="h-8 w-8 shrink-0 object-contain" priority />
              <h1 className="truncate font-serif text-lg font-bold text-[#1b2430] sm:text-xl">Heritage Place Detail</h1>
            </div>
            <Link href="/profile" aria-label="Open profile" className="grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-[#111827] text-white focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta">
              <Icon name="user" className="h-5 w-5" />
            </Link>
          </div>
        </header>

        <main className="mx-auto w-full max-w-[1040px] space-y-4 px-3 pb-6 pt-3 sm:px-5 md:space-y-5 lg:px-8">
          <div className="grid min-w-0 grid-cols-[minmax(0,1fr)] gap-4 lg:grid-cols-[minmax(0,0.9fr)_minmax(0,1.1fr)] lg:gap-5">
            <section className="min-w-0 rounded-[22px] border border-[#e8ebe9] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.05)] lg:flex lg:flex-col lg:justify-center">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <span className="font-mono text-[10px] font-semibold tracking-[0.04em] text-[#69716c]">{record.registryId}</span>
                <span className="inline-flex items-center gap-1 rounded-full bg-[#fff2ee] px-2.5 py-1 text-[10px] font-bold text-terracotta">
                  <span className="grid h-4 w-4 place-items-center rounded-full border border-current"><Icon name="check" className="h-3 w-3" /></span>
                  {record.statusLabel}
                </span>
              </div>
              <h2 className="mt-4 font-serif text-[22px] font-bold leading-7 tracking-[-0.025em] text-[#1b2430] sm:text-3xl sm:leading-9">{record.title}</h2>
              <p lang="bn" className="font-bangla mt-2 text-xl font-bold leading-7 text-[#505954] sm:text-2xl">{record.titleBangla}</p>
              <p className="mt-3 text-[11px] leading-5 text-[#69716c] sm:text-xs">{record.chronology}</p>
            </section>

            <figure className="relative min-h-64 overflow-hidden rounded-[18px] shadow-sm sm:min-h-80 lg:min-h-[360px]">
              <Image src={record.image.src} alt={record.image.alt} fill sizes="(max-width: 1023px) 100vw, 58vw" className="object-cover" priority />
              <figcaption className="absolute inset-x-0 bottom-0 flex flex-wrap items-end justify-between gap-3 bg-gradient-to-t from-[#083320]/90 via-[#083320]/45 to-transparent px-4 pb-4 pt-12 text-white">
                <span className="flex items-center gap-1.5 text-[10px] font-semibold sm:text-xs"><Icon name="camera" className="h-4 w-4" />{record.plateLabel}</span>
                <span className="shrink-0 font-mono text-[9px] text-white/75">{record.surveyLabel}</span>
              </figcaption>
            </figure>
          </div>

          <section aria-label="Record location" className="flex min-w-0 flex-wrap items-center justify-between gap-3 rounded-[22px] border border-[#e8ebe9] bg-white p-4 shadow-[0_4px_18px_rgba(27,67,50,0.05)] sm:p-5">
            <div className="flex min-w-0 flex-1 basis-40 items-start gap-3">
              <Icon name="location" className="mt-0.5 h-5 w-5 shrink-0 text-heritage" />
              <div className="min-w-0">
                <p className="text-xs font-bold text-heritage sm:text-sm">{record.location}</p>
                <p className="mt-1 font-mono text-[9px] text-[#606963] sm:text-[10px]">{record.coordinates}</p>
              </div>
            </div>
            {record.coordinateValue && (
              <button type="button" onClick={copyCoordinates} className="flex min-h-11 shrink-0 items-center gap-1.5 rounded-lg bg-[#eef4ff] px-3 text-[10px] font-semibold text-heritage">
                <Icon name="copy" className="h-4 w-4" /> Copy
              </button>
            )}
          </section>

          <div className="heritage-rule h-0.5 w-full" />

          <div className="grid min-w-0 grid-cols-[minmax(0,1fr)] gap-4 md:grid-cols-2 md:items-start lg:gap-5">
            <DossierCard title="Historical Lineage" className="md:col-span-2">
              <div className="mt-3 grid gap-3 text-xs leading-5 text-[#424b45] sm:text-sm sm:leading-6 md:grid-cols-2">
                <p>{record.historicalLineage[0]}</p>
                <p className="text-[#667069]">{record.historicalLineage[1]}</p>
              </div>
            </DossierCard>

            <DossierCard title="Why It Matters">
              <ul className="mt-3 space-y-3">
                {record.significance.map((item) => (
                  <li key={item.title} className="flex items-start gap-2.5">
                    <span className="mt-2 h-2 w-2 shrink-0 rounded-full bg-terracotta" />
                    <span className="min-w-0"><strong className="block text-xs text-heritage sm:text-sm">{item.title}</strong><span className="mt-0.5 block text-[11px] leading-[18px] text-[#667069] sm:text-xs sm:leading-5">{item.description}</span></span>
                  </li>
                ))}
              </ul>
            </DossierCard>

            <DossierCard title="Visitor Guide & Stewardship">
              <div className="mt-3 grid grid-cols-2 gap-2">
                <div className="rounded-lg bg-[#eff4ff] p-2.5"><span className="block text-[10px] font-semibold text-[#667069]">Visiting Hours</span><p className="mt-1 text-[11px] font-medium sm:text-xs">{record.visitingHours}</p></div>
                <div className="rounded-lg bg-[#eff4ff] p-2.5"><span className="block text-[10px] font-semibold text-[#667069]">Site Conditions</span><p className="mt-1 text-[11px] font-medium sm:text-xs">{record.terrain}</p></div>
              </div>
              <div className="mt-2 rounded-lg bg-[#eff4ff] p-2.5 text-[11px] leading-[18px] text-[#667069] sm:text-xs sm:leading-5"><strong className="block text-heritage">Visitor Etiquette:</strong>{record.etiquette}</div>
            </DossierCard>

            <DossierCard title="Connected Heritage">
              <span className="float-right -mt-6 font-mono text-[9px] text-muted">Related</span>
              <div className="mt-3 space-y-1">
                {record.connected.map((item) => (
                  item.href ? (
                    <Link key={item.id} href={item.href} className="flex min-h-15 w-full items-center gap-2 rounded-xl p-1 text-left hover:bg-[#f4f6f4]">
                      <span className="relative h-12 w-12 shrink-0 overflow-hidden rounded-lg"><Image src={item.image.src} alt={item.image.alt} fill sizes="48px" className="object-cover" /></span>
                      <span className="min-w-0 flex-1"><strong className="block truncate text-xs text-heritage sm:text-sm">{item.title}</strong><span className="mt-0.5 block truncate text-[10px] text-[#68716b] sm:text-xs">{item.meta}</span></span>
                      <Icon name="chevron-right" className="h-4 w-4 shrink-0 text-[#69716c]" />
                    </Link>
                  ) : (
                    <button key={item.id} type="button" onClick={() => notifyComingSoon(item.title)} className="flex min-h-15 w-full items-center gap-2 rounded-xl p-1 text-left hover:bg-[#f4f6f4]">
                      <span className="relative h-12 w-12 shrink-0 overflow-hidden rounded-lg"><Image src={item.image.src} alt={item.image.alt} fill sizes="48px" className="object-cover" /></span>
                      <span className="min-w-0 flex-1"><strong className="block truncate text-xs text-heritage sm:text-sm">{item.title}</strong><span className="mt-0.5 block truncate text-[10px] text-[#68716b] sm:text-xs">{item.meta}</span></span>
                      <Icon name="chevron-right" className="h-4 w-4 shrink-0 text-[#69716c]" />
                    </button>
                  )
                ))}
              </div>
            </DossierCard>

            <DossierCard title="Sources & Verification">
              <ul className="mt-3 space-y-1.5 text-[11px] leading-[18px] text-[#626b65] sm:text-xs sm:leading-5">
                {record.sources.map((source) => (
                  <li key={source.url}>
                    <a
                      href={source.url}
                      target="_blank"
                      rel="noreferrer"
                      className="flex min-h-11 min-w-0 max-w-full items-center text-heritage underline decoration-heritage/30 underline-offset-4 hover:decoration-heritage"
                    >
                      {source.label} ↗
                    </a>
                  </li>
                ))}
              </ul>
              <p className="mt-4 rounded-lg bg-[#fff6f2] px-3 py-2 text-[10px] leading-4 text-[#8a4a35]">Source-reviewed prototype: descriptions are compiled from the linked references and are not yet an officially verified project record.</p>
            </DossierCard>
          </div>

          <div className="sticky bottom-3 z-30 flex w-full min-w-0 flex-wrap items-stretch gap-2 rounded-2xl border border-[#e8ebe9] bg-white/92 p-2 shadow-xl backdrop-blur-md">
            <Link href="/add?mode=report" className="flex min-h-13 min-w-0 max-w-full items-center justify-center gap-2 rounded-xl border border-[#dfe4e0] bg-white px-3 py-2 text-center text-[11px] font-semibold text-[#3e4742] sm:px-5 sm:text-xs"><Icon name="edit" className="h-5 w-5 shrink-0" /><span className="min-w-0">Report Update</span></Link>
            <button type="button" onClick={() => notifyComingSoon("Directions")} className="flex min-h-13 min-w-0 flex-1 basis-36 items-center justify-center gap-2 rounded-xl bg-terracotta px-4 py-2 text-center text-xs font-bold text-white shadow-[0_8px_18px_rgba(235,87,55,0.22)] sm:text-sm"><Icon name="route" className="h-5 w-5 shrink-0" /><span className="min-w-0">Get Directions</span></button>
          </div>
        </main>
      </div>

      <div aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 top-20 z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs font-semibold text-white shadow-xl transition-all duration-200 ${toast ? "translate-y-0 opacity-100" : "-translate-y-3 opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
