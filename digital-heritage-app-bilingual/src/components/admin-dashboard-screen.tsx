"use client";

import { LocalizedContent } from '@/components/language-provider';
import Link from "next/link";
import { useState } from "react";
import { Icon, type IconName } from "@/components/icon";
import { AdminWorkspaceChrome, adminDeferredMessage } from "@/components/admin-workspace-chrome";

// Presentation-only disconnected workspace. These are navigation descriptions,
// not live records, assigned scopes, statistics, sessions or permissions.
const overview: { label: string; icon: IconName }[] = [
  { label: "Contributions Awaiting Review", icon: "archive" },
  { label: "Records Needing Updates", icon: "edit" },
  { label: "Published Records", icon: "shield" },
  { label: "Restricted Records", icon: "lock" },
];
const tools: { title: string; description: string; icon: IconName; destination: string }[] = [
  { title: "Review Contributions", description: "Inspect submitted information and supporting evidence.", icon: "check", destination: "Review Queue" },
  { title: "Maintain Heritage Records", description: "Manage Food, Places and Culture within assigned scope.", icon: "book-open", destination: "Heritage Records" },
  { title: "Review Media", description: "Browse existing pilot photographs and their usage.", icon: "gallery", destination: "Media Library" },
  { title: "Verification Manager", description: "Review pilot records and preview a proposed verification outcome.", icon: "shield", destination: "Verification Manager" },
  { title: "Status Manager", description: "Review record status and preview publication visibility.", icon: "eye", destination: "Status Manager" },
  { title: "Tags Manager", description: "Explore example tags and preview local label changes.", icon: "archive", destination: "Tags Manager" },
  { title: "Activity & Audit", description: "Trace changes and review decisions when the service is connected.", icon: "history", destination: "Activity & Audit" },
];
const principles = [
  "Submission does not mean publication.",
  "Verification and publication are separate decisions.",
  "Sensitive cultural information may require restricted visibility.",
  "Administrators operate only within assigned permissions.",
];
const focus = "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta";
const card = "min-w-0 rounded-[22px] border border-[#e5e8ee] bg-white p-4 shadow-[0_2px_6px_rgba(27,67,50,0.03)] sm:p-5 lg:p-6";
const heading = "font-serif text-xl font-bold leading-7 text-[#172019]";

export function AdminDashboardScreen() {
  const [feedback, setFeedback] = useState("");
  const defer = (label: string) => setFeedback(adminDeferredMessage(label));

  return (
    <LocalizedContent><div data-admin-dashboard-screen data-admin-workspace-screen className="min-h-screen bg-[#edf0f5] [overflow-wrap:anywhere]">
      <div className="relative mx-auto min-h-screen max-w-[1440px] bg-parchment lg:pl-60">
        <AdminWorkspaceChrome active="Dashboard" onDeferred={defer} />
        <main id="admin-main" tabIndex={-1} className="min-w-0 space-y-4 px-3 py-3 outline-none sm:space-y-5 sm:px-5 sm:py-5 lg:space-y-6 lg:px-7 lg:py-6">
          <section aria-labelledby="admin-title" className="min-w-0 rounded-[22px] border-t-[3px] border-[#a23e18] bg-heritage text-white shadow-[0_4px_8px_rgba(27,67,50,0.08)] lg:bg-heritage-deep">
            <div className="flex min-w-0 items-start gap-3 p-4 sm:p-5 lg:p-6"><div className="min-w-0 flex-1"><span className="font-mono text-[9px] uppercase leading-5 tracking-[0.08em] text-[#a5d0b9]">Administrative workspace · Prototype preview</span><div className="mt-1 flex flex-wrap items-baseline gap-x-3 gap-y-1"><h1 id="admin-title" className="font-serif text-[24px] font-bold leading-8 lg:text-[28px] lg:leading-9">Admin Dashboard</h1><p lang="bn" className="font-bangla text-base leading-7 text-[#a5d0b9] lg:text-lg">প্রশাসনিক ড্যাশবোর্ড</p></div><p className="mt-2 max-w-2xl text-xs leading-6 text-[#e8f2ec] lg:text-sm">Review contributions and maintain heritage information within assigned permissions.</p></div><span aria-hidden="true" className="hidden h-12 w-12 shrink-0 place-items-center rounded-xl bg-white/10 text-[#a5d0b9] sm:grid"><Icon name="dashboard" className="h-6 w-6" /></span></div>
          </section>
          <aside aria-labelledby="admin-disconnected-title" className="flex min-w-0 items-start gap-3 rounded-[22px] bg-[#e6edfc] p-4 sm:p-5"><span aria-hidden="true" className="grid h-9 w-9 shrink-0 place-items-center rounded-lg bg-[#dfe8fc] text-[#a23e18]"><Icon name="shield" className="h-5 w-5" /></span><div className="min-w-0"><h2 id="admin-disconnected-title" className="text-xs font-semibold leading-6 text-ink sm:text-sm">Administration not connected</h2><p className="mt-1 text-xs leading-6 text-[#414844] sm:text-sm">Administration is not connected in this prototype. No live submissions, assigned permissions or publication actions are available.</p></div></aside>
          <div role="status" aria-label="Workspace feedback" aria-live="polite" aria-atomic="true" className={feedback ? "" : "sr-only"}>{feedback ? <p className="rounded-xl border border-[#d0dfd5] bg-[#eaf1ed] p-4 text-xs font-semibold leading-6 text-heritage">{feedback}</p> : null}</div>

          <div className="grid min-w-0 gap-4 sm:gap-5 lg:grid-cols-[minmax(0,3fr)_minmax(0,2fr)] lg:gap-6">
            <div className="min-w-0 space-y-4 sm:space-y-5 lg:space-y-6">
              <section aria-labelledby="scope-title" className={`${card} space-y-3`}>
                <div className="flex min-w-0 flex-wrap items-start justify-between gap-2"><h2 id="scope-title" className={`${heading} flex min-w-0 flex-1 basis-44 items-start gap-2`}><Icon name="compass" className="mt-1 h-5 w-5 shrink-0 text-heritage" /><span className="min-w-0">Geographic Scope</span></h2><span className="rounded-md bg-[#e0e8fc] px-2 py-1 font-mono text-[9px] leading-5 text-[#414844]">No scope assigned</span></div>
                <p className="text-xs leading-6 text-[#414844] sm:text-sm">Only Super Admin can assign geographic scope and permissions.</p>
                <div className="rounded-xl bg-[#eef2ff] p-3"><p className="text-xs font-semibold leading-6 text-heritage">Pilot geography: Sylhet Division.</p><p className="mt-1 text-xs leading-6 text-[#414844]">Viewing this dashboard does not grant administrative control or permissions.</p></div>
              </section>
              <section aria-labelledby="overview-title" className="min-w-0 space-y-2">
                <div className="flex flex-wrap items-baseline justify-between gap-1 px-1"><h2 id="overview-title" className="font-mono text-[10px] font-semibold uppercase leading-5 tracking-wide text-[#414844]">Overview</h2><p className="font-mono text-[9px] leading-5 text-[#59615c]">Not connected</p></div>
                <dl className="grid min-w-0 grid-cols-2 gap-2.5 sm:gap-3">{overview.map((entry) => <div key={entry.label} className="flex min-h-36 min-w-0 flex-col justify-between rounded-[22px] border border-[#e5e8ee] bg-white p-4 shadow-[0_2px_6px_rgba(27,67,50,0.03)]"><div className="flex items-start justify-between gap-2"><dt className="min-w-0 text-xs font-semibold leading-6 text-[#344039]">{entry.label}</dt><Icon name={entry.icon} className="mt-1 hidden h-4 w-4 shrink-0 text-heritage sm:block" /></div><div className="mt-3 flex flex-wrap items-end justify-between gap-1"><dd aria-label="Count unavailable" className="font-mono text-[28px] font-semibold leading-9 text-heritage-deep">—</dd><span className="rounded bg-[#eef2ff] px-1.5 font-mono text-[9px] leading-5 text-[#59615c]">Not connected</span></div></div>)}</dl>
              </section>
              <section aria-labelledby="review-title" className={`${card} space-y-4`}>
                <h2 id="review-title" className={`${heading} flex items-start gap-2`}><Icon name="check" className="mt-1 h-5 w-5 shrink-0 text-heritage" /><span className="min-w-0">Contribution Review</span></h2>
                <div className="rounded-xl bg-[#eef2ff] px-3 py-5 text-center lg:py-7"><span aria-hidden="true" className="mx-auto grid h-16 w-16 place-items-center rounded-2xl bg-[#e0e8fc] text-[#59615c]"><Icon name="archive" className="h-8 w-8" /></span><h3 className="mt-3 text-sm font-semibold leading-7 text-ink lg:font-serif lg:text-xl">No live review queue is connected.</h3><p className="mx-auto mt-1 max-w-sm text-xs leading-6 text-[#414844] sm:text-sm">Citizen contributions must be reviewed before publication.</p></div>
                <Link href="/admin/review-queue" className={`flex min-h-12 w-full items-center justify-center gap-2 rounded-lg bg-[#a23e18] px-3 py-3 text-xs font-semibold leading-6 text-white hover:bg-[#822801] sm:text-sm ${focus}`}><Icon name="archive" className="h-5 w-5 shrink-0" /><span>Open Review Queue</span></Link>
              </section>
            </div>
            <div className="min-w-0 space-y-4 sm:space-y-5 lg:space-y-6">
<section aria-labelledby="tools-title" className="min-w-0 space-y-2.5"><div className="px-1"><h2 id="tools-title" className={heading}>Workspace Tools</h2><p className="mt-1 text-xs leading-6 text-[#59615c]">Planned heritage maintenance tools</p></div><div className="space-y-2.5">{tools.map((tool) => ["Review Queue", "Heritage Records", "Media Library", "Verification Manager", "Status Manager", "Tags Manager", "Activity & Audit"].includes(tool.destination) ? <Link key={tool.title} href={tool.destination === "Tags Manager" ? "/admin/tags" : tool.destination === "Status Manager" ? "/admin/status" : tool.destination === "Verification Manager" ? "/admin/verification" : tool.destination === "Activity & Audit" ? "/admin/activity-audit" : tool.destination === "Review Queue" ? "/admin/review-queue" : tool.destination === "Media Library" ? "/admin/media-library" : "/admin/heritage-records"} className={`group flex min-h-20 w-full min-w-0 items-center gap-3 rounded-[22px] border border-[#e5e8ee] bg-white p-4 text-left shadow-[0_2px_6px_rgba(27,67,50,0.03)] hover:bg-[#eef2ff] ${focus}`}><span aria-hidden="true" className="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-[#e6edfc] text-heritage"><Icon name={tool.icon} className="h-5 w-5" /></span><span className="min-w-0 flex-1"><span className="block text-xs font-semibold leading-6 text-ink sm:text-sm">{tool.title}</span><span className="mt-0.5 block text-xs leading-6 text-[#59615c]">{tool.description}</span></span><Icon name="chevron-right" className="h-4 w-4 shrink-0 text-[#59615c]" /></Link> : <button key={tool.title} type="button" onClick={() => defer(tool.destination)} className={`group flex min-h-20 w-full min-w-0 items-center gap-3 rounded-[22px] border border-[#e5e8ee] bg-white p-4 text-left shadow-[0_2px_6px_rgba(27,67,50,0.03)] hover:bg-[#eef2ff] ${focus}`}><span aria-hidden="true" className="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-[#e6edfc] text-heritage"><Icon name={tool.icon} className="h-5 w-5" /></span><span className="min-w-0 flex-1"><span className="block text-xs font-semibold leading-6 text-ink sm:text-sm">{tool.title}</span><span className="mt-0.5 block text-xs leading-6 text-[#59615c]">{tool.description}</span></span><Icon name="chevron-right" className="h-4 w-4 shrink-0 text-[#59615c]" /></button>)}</div></section>
              <section aria-labelledby="workflow-title" className={`${card} space-y-4`}>
                <div className="space-y-2"><span className="inline-block rounded-md bg-[#dde9e0] px-2 py-1 font-mono text-[9px] uppercase leading-5 text-heritage">Planned workflow</span><h2 id="workflow-title" className={heading}>Review Workflow Guidance</h2></div>
                <ol aria-label="Planned review and publication workflow" className="grid min-w-0 grid-cols-4 gap-1 rounded-xl bg-[#eef2ff] p-2 text-center">{["Submission", "Review", "Verification", "Publication"].map((step, index) => <li key={step} className="min-w-0"><span aria-hidden="true" className="mx-auto grid h-7 w-7 place-items-center rounded-full bg-[#dfe8fc] font-mono text-[10px] leading-5 text-heritage">{index + 1}</span><span className="mt-1 block font-mono text-[9px] leading-5 text-[#414844]">{step}</span></li>)}</ol>
                <ul className="space-y-3">{principles.map((text) => <li key={text} className="flex items-start gap-2 text-xs leading-6 text-[#414844]"><Icon name="shield" className="mt-1 h-4 w-4 shrink-0 text-[#a23e18]" /><span className="min-w-0">{text}</span></li>)}</ul>
              </section>
            </div>
          </div>
          <section aria-labelledby="activity-title" className={`${card} space-y-3`}><h2 id="activity-title" className={`${heading} flex items-start gap-2`}><Icon name="history" className="mt-1 h-5 w-5 shrink-0 text-heritage" /><span className="min-w-0">Recent Activity</span></h2><div className="flex min-w-0 items-start gap-3 rounded-xl bg-[#eef2ff] p-4"><Icon name="history" className="mt-1 h-5 w-5 shrink-0 text-[#59615c]" /><div className="min-w-0"><p className="text-xs font-semibold leading-6 text-[#414844] sm:text-sm">Activity logging is not connected.</p><p className="mt-1 text-xs leading-6 text-[#59615c]">Administrative changes will be recorded here when the service is connected.</p></div></div></section>
          <p className="px-2 py-3 text-center font-mono text-[10px] leading-6 text-[#414844]">Local prototype — no administrative changes are sent to a server.</p>
        </main>
      </div>
    </div></LocalizedContent>
  );
}
