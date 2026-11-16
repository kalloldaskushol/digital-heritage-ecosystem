"use client";

import { LocalizedContent } from '@/components/language-provider';
import { useEffect, useState, type ReactNode } from "react";
import { AdminWorkspaceChrome, adminDeferredMessage } from "@/components/admin-workspace-chrome";

export function AdminPublicationFrame({ children }: { children: ReactNode }) {
  const [feedback, setFeedback] = useState("");
  useEffect(() => { if (feedback) window.scrollTo({ top: 0, behavior: "instant" }); }, [feedback]);
  return <LocalizedContent><div data-admin-publication-screen data-admin-workspace-screen className="min-h-screen bg-[#edf0f5] [overflow-wrap:anywhere]">
    <div className="relative mx-auto min-h-screen max-w-[1440px] bg-parchment lg:pl-60">
      <AdminWorkspaceChrome active="Status Manager" skipLabel="Skip to publication content" onDeferred={(label) => setFeedback(adminDeferredMessage(label))} />
      <main id="admin-main" tabIndex={-1} className="mx-auto min-w-0 max-w-[620px] space-y-4 px-3 py-3 outline-none sm:px-5 sm:py-5">
        <div role="status" aria-label="Workspace feedback" aria-live="polite" aria-atomic="true" className={feedback ? "rounded-xl bg-[#eaf1ed] p-4 text-xs leading-6 text-heritage" : "sr-only"}>{feedback}</div>
        {children}
        <p className="rounded-xl bg-[#e0e8fc] p-4 text-center font-mono text-[10px] leading-6 text-[#414844]">Local prototype — no publication decisions or visibility changes are sent to a server.</p>
      </main>
    </div>
  </div></LocalizedContent>;
}
