"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { Icon } from "@/components/icon";
import { sylhetiDhamailRecord as record } from "@/lib/heritage-data";

export function CultureDetailScreen() {
  return (
    <LocalizedContent><div className="min-h-screen overflow-x-clip bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1100px] overflow-x-clip bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-17 items-center justify-between gap-3 px-3 py-2.5 sm:px-5 lg:px-8">
            <Link href="/culture" className="flex min-h-11 shrink-0 items-center gap-2 rounded-xl px-2 text-xs font-semibold text-[#344039] hover:bg-[#f2f4f3]"><Icon name="arrow-left" className="h-5 w-5" />Culture Vault</Link>
            <div className="min-w-0 text-right"><p className="truncate font-serif text-sm font-bold text-heritage sm:text-base">Sylheti Dhamail</p><p className="font-bangla truncate text-[10px] font-semibold text-terracotta">সিলেটি ধামাইল</p></div>
          </div>
          <div className="flex justify-end border-t border-[#f0f1f0] px-3 py-1.5 sm:px-5 lg:px-8"><span className="rounded-md bg-[#fff0e9] px-2.5 py-1 font-mono text-[9px] font-semibold uppercase tracking-[0.06em] text-[#8c321c]">Source Review Pending</span></div>
        </header>

        <main className="space-y-5 px-3 pb-28 pt-3 sm:px-5 md:pb-16 lg:px-8">
          <section className="grid gap-4 lg:grid-cols-[minmax(310px,0.78fr)_minmax(0,1.22fr)] lg:items-stretch">
            <article className="rounded-[20px] border border-[#e8ebe9] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.05)] sm:p-6">
              <div className="flex items-center justify-between gap-3"><span className="font-mono text-[9px] font-semibold uppercase tracking-[0.12em] text-[#a23e18]">Culture record</span><span className="rounded-md bg-[#eef4ff] px-2 py-1 font-mono text-[9px] font-semibold text-[#536274]">{record.registryId}</span></div>
              <h1 className="mt-3 font-serif text-3xl font-bold leading-tight text-[#1b2430] sm:text-4xl">Sylheti Dhamail</h1>
              <p className="font-bangla mt-1 text-base font-semibold text-terracotta">{record.titleBangla}</p>
              <p className="mt-4 text-xs font-semibold text-[#4f5953]">Living Folklore · Communal Song and Dance</p>
              <p className="mt-2 flex items-start gap-1.5 text-[11px] leading-5 text-[#68716b]"><Icon name="location" className="mt-0.5 h-4 w-4 shrink-0 text-terracotta" />{record.location}</p>
              <p className="mt-4 rounded-xl border border-[#efd6c8] bg-[#fff7f2] p-3 text-xs leading-5 text-[#67301f]">Prototype record compiled for design and research review. Formal community and institutional verification remains pending.</p>
            </article>

            <figure className="overflow-hidden rounded-[20px] border border-[#e0e5e1] bg-[#18221d] shadow-[0_8px_24px_rgba(27,67,50,0.1)]">
              <div className="relative aspect-[16/10] min-h-56 sm:aspect-video">
                <Image src={record.image.src} alt={record.image.alt} fill priority sizes="(max-width: 1023px) 100vw, 65vw" className="object-cover" />
                <div className="absolute inset-0 bg-gradient-to-t from-black/55 via-transparent to-transparent" />
                <span className="absolute bottom-3 left-3 rounded-md bg-heritage/90 px-2.5 py-1 font-mono text-[9px] font-semibold text-white">Living Folklore</span>
              </div>
              <figcaption className="bg-white px-4 py-3 font-mono text-[9px] leading-4 text-[#6a746e]">Prototype documentary image · Media rights review pending</figcaption>
            </figure>
          </section>

          <div className="grid gap-5 lg:grid-cols-[minmax(0,1fr)_340px]">
            <div className="space-y-5">
              <section aria-labelledby="overview-title" className="rounded-[20px] border border-[#dbe5f7] bg-[#eef4ff] p-5">
                <p className="font-mono text-[9px] font-semibold uppercase tracking-[0.12em] text-heritage">Record overview</p>
                <h2 id="overview-title" className="mt-1 font-serif text-xl font-bold">Overview</h2>
                <p className="mt-3 text-sm leading-7 text-[#4f5b54]">{record.overview}</p>
              </section>

              <section aria-labelledby="history-title" className="rounded-[20px] border border-[#e8ebe9] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.04)]">
                <p className="font-mono text-[9px] font-semibold uppercase tracking-[0.12em] text-terracotta">Source-qualified context</p>
                <h2 id="history-title" className="mt-1 font-serif text-xl font-bold">Historical Context</h2>
                <p className="mt-3 text-sm leading-7 text-[#59635d]">{record.historicalContext}</p>
              </section>

              <section aria-labelledby="practice-title">
                <div className="mb-3 flex items-center gap-2"><span className="h-5 w-1 rounded-full bg-heritage" /><h2 id="practice-title" className="font-serif text-xl font-bold">How It Is Practiced</h2></div>
                <div className="grid gap-3 sm:grid-cols-2">
                  {record.practices.map((practice, index) => <article key={practice.title} className="flex items-start gap-3 rounded-[16px] border border-[#e8ebe9] bg-white p-4 shadow-[0_3px_12px_rgba(27,67,50,0.04)]"><span className="grid h-8 w-8 shrink-0 place-items-center rounded-lg bg-heritage font-mono text-[10px] font-bold text-white">{String(index + 1).padStart(2, "0")}</span><div><h3 className="text-xs font-bold text-[#27322b]">{practice.title}</h3><p className="mt-1 text-xs leading-5 text-[#68716b]">{practice.description}</p></div></article>)}
                </div>
              </section>

              <section aria-labelledby="matters-title">
                <div className="mb-3 flex items-center gap-2"><span className="h-5 w-1 rounded-full bg-terracotta" /><h2 id="matters-title" className="font-serif text-xl font-bold">Why It Matters</h2></div>
                <div className="grid gap-3 sm:grid-cols-3">
                  {record.significance.map((item) => <article key={item.title} className="rounded-[16px] border border-[#e8ebe9] bg-white p-4 shadow-[0_3px_12px_rgba(27,67,50,0.04)]"><span className="grid h-9 w-9 place-items-center rounded-xl bg-[#fff0e9] text-terracotta"><Icon name="community" className="h-[18px] w-[18px]" /></span><h3 className="mt-3 text-xs font-bold text-[#27322b]">{item.title}</h3><p className="mt-1 text-xs leading-5 text-[#68716b]">{item.description}</p></article>)}
                </div>
              </section>

              <section aria-labelledby="protocol-title" className="rounded-[20px] border border-[#dbe5f7] bg-[#eef4ff] p-5">
                <div className="flex items-center gap-3"><span className="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-white text-heritage"><Icon name="shield" className="h-5 w-5" /></span><div><p className="font-mono text-[9px] font-semibold uppercase tracking-[0.1em] text-terracotta">Custodial ethics</p><h2 id="protocol-title" className="font-serif text-xl font-bold">Responsible Documentation</h2></div></div>
                <ul className="mt-4 grid gap-2.5">
                  {record.documentationProtocol.map((item) => <li key={item} className="flex items-start gap-2.5 text-xs leading-5 text-[#46544b]"><span className="mt-1 grid h-4 w-4 shrink-0 place-items-center rounded-full bg-[#ffe3dc] text-[#a23e18]"><Icon name="check" className="h-2.5 w-2.5" /></span>{item}</li>)}
                </ul>
              </section>
            </div>

            <aside className="space-y-5">
              <section aria-labelledby="evidence-title" className="rounded-[20px] border border-[#e8ebe9] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.04)]">
                <div className="flex items-start justify-between gap-3"><div><p className="font-mono text-[9px] font-semibold uppercase tracking-[0.1em] text-[#6d756f]">Evidence checklist</p><h2 id="evidence-title" className="mt-1 font-serif text-xl font-bold">Evidence Still Needed</h2></div><span className="rounded-md bg-[#eef4ff] px-2 py-1 font-mono text-[9px] font-semibold text-[#536274]">0 / {record.verificationNeeded.length}</span></div>
                <p className="mt-2 text-xs leading-5 text-[#68716b]">The following documentation criteria remain unverified for formal inclusion.</p>
                <ul className="mt-4 grid gap-2">
                  {record.verificationNeeded.map((item) => <li key={item} className="flex items-start gap-2.5 rounded-xl bg-[#f7f8f7] px-3 py-3 text-xs leading-5 text-[#4f5953]"><span aria-hidden="true" className="mt-0.5 h-4 w-4 shrink-0 rounded border border-[#cfd6d1] bg-white" />{item}</li>)}
                </ul>
              </section>

              <section aria-labelledby="related-title">
                <div className="mb-3 flex items-end justify-between gap-3"><h2 id="related-title" className="font-serif text-xl font-bold">Related Heritage</h2><span className="font-mono text-[8px] font-semibold uppercase tracking-[0.08em] text-terracotta">Related community heritage</span></div>
                {record.related.map((item) => <article key={item.id} className="overflow-hidden rounded-[16px] border border-[#e8ebe9] bg-white shadow-[0_3px_12px_rgba(27,67,50,0.04)]"><div className="relative h-32"><Image src={item.image.src} alt={item.image.alt} fill sizes="340px" className="object-cover" /></div><div className="p-3"><div className="flex items-start justify-between gap-2"><div><h3 className="text-xs font-bold">{item.title}</h3><p className="mt-1 text-[10px] text-[#68716b]">{item.location}</p></div><span className="rounded-md bg-[#fff0e9] px-2 py-1 font-mono text-[8px] font-semibold text-[#8c321c]">Under Review</span></div></div></article>)}
              </section>

              <section aria-labelledby="sources-title" className="rounded-[20px] border border-[#e8ebe9] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.04)]">
                <p className="font-mono text-[9px] font-semibold uppercase tracking-[0.1em] text-heritage">Sources & verification</p>
                <h2 id="sources-title" className="mt-1 font-serif text-xl font-bold">Current References</h2>
                <div className="mt-4 grid gap-2">
                  {record.sources.map((source) => <a key={source.url} href={source.url} target="_blank" rel="noreferrer" className="flex min-h-12 items-center justify-between gap-3 rounded-xl border border-[#dfe4e0] bg-[#f8faf8] px-3 py-2 text-xs font-semibold leading-5 text-[#28332c] hover:bg-[#f0f4f1]"><span>{source.label}</span><Icon name="arrow-right" className="h-4 w-4 shrink-0" /></a>)}
                </div>
                <p className="mt-4 rounded-xl bg-[#eef4ff] p-3 text-[11px] leading-5 text-[#4c5b6d]">This source supports preliminary cultural context. Community review and additional institutional or academic evidence remain necessary.</p>
              </section>
            </aside>
          </div>
        </main>

        <div className="fixed inset-x-0 bottom-0 z-30 border-t border-[#e1e5e2] bg-white/96 p-2.5 shadow-[0_-8px_24px_rgba(27,67,50,0.08)] backdrop-blur-md md:sticky md:mx-auto md:max-w-[1100px]">
          <div className="mx-auto flex max-w-xl gap-2"><Link href="/add?mode=report" className="flex min-h-12 flex-1 items-center justify-center gap-2 rounded-xl border border-[#dce2de] bg-white px-3 text-xs font-bold text-[#303a34]"><Icon name="edit" className="h-4 w-4" />Suggest Evidence</Link><Link href="/add?mode=report" className="flex min-h-12 flex-1 items-center justify-center gap-2 rounded-xl bg-heritage px-3 text-xs font-bold text-white"><Icon name="save" className="h-4 w-4" />Report Update</Link></div>
        </div>
      </div>
    </div></LocalizedContent>
  );
}
