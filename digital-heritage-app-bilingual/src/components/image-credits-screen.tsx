"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { heritageImageEntries } from "@/lib/heritage-images";



export function ImageCreditsScreen() {
  const pendingCount = heritageImageEntries.filter(
    ([, image]) => image.rightsStatus === "prototype-only",
  ).length;

  return (
    <LocalizedContent><main className="min-h-screen bg-[#f2f4f1] px-4 py-8 text-[#182119] sm:px-6 sm:py-12">
      <div className="mx-auto max-w-4xl">
        <Link
          href="/"
          className="inline-flex min-h-11 items-center rounded-xl px-3 text-sm font-semibold text-[#1b4332] hover:bg-white focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#1b4332]"
        >
          ← Back to Explore
        </Link>

        <header className="mt-4 rounded-[28px] bg-[#1b4332] p-6 text-white shadow-[0_16px_40px_rgba(27,67,50,0.15)] sm:p-9">
          <p className="font-mono text-[10px] font-semibold uppercase tracking-[0.14em] text-[#f09a77]">
            Media provenance register
          </p>
          <h1 className="mt-2 font-serif text-3xl font-bold sm:text-4xl">
            Image Credits & Rights
          </h1>
          <p className="mt-3 max-w-2xl text-sm leading-6 text-[#e4efe8]">
            Every documentary photograph used by this prototype is stored locally. Its original source, creator, license status, and delivery changes are recorded below.
          </p>
        </header>

        <aside className="mt-5 rounded-2xl border border-[#efb19f] bg-[#fff1ec] p-4 text-[#6f2818]" aria-label="Prototype media rights notice">
          <p className="text-sm font-bold">Prototype media—rights review pending</p>
          <p className="mt-1 text-xs leading-5">
            {pendingCount} editorial images are included only in this private prototype. They must be licensed or replaced before a public production release.
          </p>
        </aside>

        <section aria-labelledby="credit-list-title" className="mt-7">
          <h2 id="credit-list-title" className="font-serif text-2xl font-bold">
            Source register
          </h2>
          <div className="mt-4 grid gap-4 md:grid-cols-2">
            {heritageImageEntries.map(([id, image]) => (
              <article key={id} className="overflow-hidden rounded-[22px] border border-[#e1e6e2] bg-white shadow-[0_5px_18px_rgba(27,67,50,0.05)]">
                <div className="relative h-48 bg-[#e8ece9]">
                  <Image src={image.src} alt={image.alt} fill sizes="(max-width: 767px) 100vw, 50vw" className="object-cover" />
                </div>
                <div className="space-y-3 p-4">
                  <div className="flex items-start justify-between gap-3">
                    <div>
                      <p className="font-mono text-[9px] uppercase tracking-[0.1em] text-[#7b847e]">{id}</p>
                      <h3 className="mt-1 text-sm font-bold">{image.alt}</h3>
                    </div>
                    <span className={`shrink-0 rounded-full px-2.5 py-1 text-[9px] font-bold uppercase tracking-[0.04em] ${image.rightsStatus === "cleared" ? "bg-[#e2f5e9] text-[#17633b]" : "bg-[#ffe1d8] text-[#9d321b]"}`}>
                      {image.rightsStatus === "cleared" ? "Cleared" : "Prototype only"}
                    </span>
                  </div>

                  <dl className="space-y-2 text-xs leading-5">
                    <div><dt className="font-semibold text-[#4b554f]">Creator</dt><dd>{image.creator}</dd></div>
                    <div><dt className="font-semibold text-[#4b554f]">License</dt><dd>{image.licenseUrl ? <a href={image.licenseUrl} target="_blank" rel="noreferrer" className="font-semibold text-[#1b6447] underline decoration-[#9dbbaa] underline-offset-2 hover:text-[#0f3e2c]">{image.licenseName}</a> : image.licenseName}</dd></div>
                    <div><dt className="font-semibold text-[#4b554f]">Local changes</dt><dd>{image.modifications}</dd></div>
                  </dl>

                  {image.sourceUrl ? (
                    <a href={image.sourceUrl} target="_blank" rel="noreferrer" className="inline-flex min-h-11 items-center rounded-xl border border-[#d8dfda] px-3 text-xs font-semibold text-[#1b4332] hover:bg-[#f1f5f2] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#1b4332]">
                      Open original source ↗
                    </a>
                  ) : (
                    <p className="rounded-xl border border-[#efd1c7] bg-[#fff7f4] px-3 py-2 text-xs leading-5 text-[#7d3b2c]">
                      User-supplied file; original source not provided.
                    </p>
                  )}
                </div>
              </article>
            ))}
          </div>
        </section>
      </div>
    </main></LocalizedContent>
  );
}
