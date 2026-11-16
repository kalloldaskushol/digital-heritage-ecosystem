"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useRef, useState } from "react";
import { Icon, type IconName } from "@/components/icon";

const workspaceItems: { label: string; icon: IconName; href?: string }[] = [
  { label: "Dashboard", icon: "dashboard", href: "/admin" },
  { label: "Review Queue", icon: "check", href: "/admin/review-queue" },
  { label: "Heritage Records", icon: "building", href: "/admin/heritage-records" },
  { label: "Media Library", icon: "gallery", href: "/admin/media-library" },
  { label: "Verification Manager", icon: "shield", href: "/admin/verification" },
  { label: "Status Manager", icon: "eye", href: "/admin/status" },
  { label: "Tags Manager", icon: "archive", href: "/admin/tags" },
  { label: "Activity & Audit", icon: "history", href: "/admin/activity-audit" },
];
export const adminFocus = "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta";
export const adminDeferredMessage = (label: string) => `${label} will be available in a later build step. No administrative changes were made.`;

// Navigation only: this component never grants access, creates a session or reads citizen storage.
export function AdminWorkspaceChrome({ active, onDeferred, skipLabel }: {
  active: "Dashboard" | "Review Queue" | "Heritage Records" | "Media Library" | "Verification Manager" | "Status Manager" | "Tags Manager" | "Activity & Audit";
  onDeferred: (label: string) => void;
  skipLabel?: string;
}) {
  const [menuOpen, setMenuOpen] = useState(false);
  const toggleRef = useRef<HTMLButtonElement>(null);
  const closeMenu = () => { setMenuOpen(false); toggleRef.current?.focus(); };
  const navigation = (mobile: boolean) => (
    <nav id={mobile ? "admin-mobile-menu" : undefined} aria-label={mobile ? "Mobile workspace" : "Administrative workspace"} className="space-y-1">
      {workspaceItems.map((item) => {
        const selected = item.label === active;
        const classes = `flex min-h-12 w-full min-w-0 items-center gap-2.5 rounded-lg px-3 py-2 text-left leading-6 ${selected ? "bg-heritage text-sm font-semibold text-white" : "text-xs font-medium text-[#414844] hover:bg-[#e2e9f5]"} ${adminFocus}`;
        const content = <><Icon name={item.icon} className="h-5 w-5 shrink-0" /><span className="min-w-0">{item.label}</span></>;
        return item.href ? <Link key={item.label} href={item.href} aria-current={selected ? "page" : undefined} onClick={() => { if (mobile) closeMenu(); }} className={classes}>{content}</Link> : <button key={item.label} type="button" onClick={() => { onDeferred(item.label); if (mobile) closeMenu(); }} className={classes}>{content}</button>;
      })}
    </nav>
  );

  return <LocalizedContent><>
    <a href="#admin-main" className={`sr-only z-[70] rounded-lg bg-white p-3 text-sm font-semibold text-heritage focus:not-sr-only focus:fixed focus:left-4 focus:top-4 ${adminFocus}`}>{skipLabel ?? (active === "Dashboard" ? "Skip to dashboard content" : "Skip to review queue content")}</a>
    <aside aria-label="Workspace sidebar" className="fixed inset-y-0 left-[max(0px,calc((100vw-1440px)/2))] z-40 hidden w-60 overflow-y-auto border-r border-[#e5e8ee] bg-[#eef2ff] px-4 py-5 lg:block">
      <div className="flex min-h-full min-w-0 flex-col gap-5">
        <div>
          <Link href="/" className={`flex min-h-12 min-w-0 items-center gap-2 rounded-lg ${adminFocus}`}><Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={40} height={40} className="h-10 w-10 shrink-0 object-contain" /><span className="min-w-0 font-serif text-xl font-bold leading-7 text-heritage">Heritage Ecosystem</span></Link>
          <p className="mt-2 text-xs leading-6 text-[#414844]">Administrative Workspace</p>
          <div className="mt-2 flex flex-wrap gap-1.5 font-mono text-[9px] leading-5"><span className="rounded bg-heritage px-1.5 text-white">Sylhet Pilot</span><span className="rounded bg-[#e0e8fc] px-1.5 text-[#414844]">Prototype preview</span></div>
        </div>
        <Link href="/" className={`flex min-h-12 items-center justify-center gap-2 rounded-lg bg-[#e0e8fc] px-2 py-2 text-center text-xs font-semibold leading-6 text-heritage ${adminFocus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" /><span>Back to Citizen App</span></Link>
        {navigation(false)}
        <p className="mt-auto pt-5 font-mono text-[10px] leading-6 text-[#414844]">Local prototype — no administrative access granted.</p>
      </div>
    </aside>
    <header onKeyDown={(event) => { if (event.key === "Escape" && menuOpen) { event.preventDefault(); closeMenu(); } }} className="sticky top-0 z-40 border-b border-[#e5e8ee] bg-parchment/95 px-3 py-2.5 backdrop-blur-md sm:px-5 lg:px-7 lg:py-3">
      <div className="flex min-h-12 min-w-0 items-center justify-between gap-2">
        <Link href="/" className={`flex min-h-12 min-w-0 items-center gap-2 rounded-lg ${adminFocus}`}><Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={36} height={36} className="h-8 w-8 shrink-0 object-contain" priority /><span className="min-w-0"><span className="block text-[13px] font-bold leading-5 text-heritage lg:font-serif lg:text-xl lg:leading-7">Digital Heritage Ecosystem</span><span className="block text-[10px] leading-5 text-[#a23e18] lg:text-xs">Administrative Workspace</span></span></Link>
        <button ref={toggleRef} type="button" aria-label={menuOpen ? "Close workspace menu" : "Open workspace menu"} aria-expanded={menuOpen} aria-controls="admin-mobile-menu" onClick={() => setMenuOpen((current) => !current)} className={`grid h-12 w-12 shrink-0 place-items-center rounded-lg bg-[#e0e8fc] text-heritage lg:hidden ${adminFocus}`}><Icon name={menuOpen ? "x" : "menu"} className="h-5 w-5" /></button>
        <Link href="/profile" aria-label="Open citizen profile" className={`hidden h-12 w-12 shrink-0 place-items-center rounded-xl bg-heritage-deep text-white lg:grid ${adminFocus}`}><Icon name="user" className="h-5 w-5" /></Link>
      </div>
      <div className="mt-1 flex min-w-0 flex-wrap items-center justify-between gap-1.5 lg:hidden"><Link href="/" className={`flex min-h-12 items-center gap-1.5 rounded-lg px-1 text-[11px] font-semibold leading-6 text-heritage ${adminFocus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" /><span>Back to Citizen App</span></Link><div className="flex flex-wrap gap-1 font-mono text-[9px] leading-5"><span className="rounded bg-heritage px-1.5 py-0.5 text-white">Sylhet Pilot</span><span className="rounded bg-[#e0e8fc] px-1.5 py-0.5 text-[#414844]">Prototype preview</span></div></div>
      <div hidden={!menuOpen} className="mt-2 max-h-[50dvh] overflow-y-auto rounded-xl border border-[#d9e2ed] bg-[#eef2ff] p-2 lg:hidden">{navigation(true)}</div>
    </header>
  </></LocalizedContent>;
}
