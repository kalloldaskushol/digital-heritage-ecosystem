"use client";

import { LocalizedContent } from '@/components/language-provider';
import { useEffect, useState, type ReactNode } from "react";
import { AdminWorkspaceChrome, adminDeferredMessage } from "@/components/admin-workspace-chrome";

export function AdminMediaFrame({ children }: { children: ReactNode }) {
  const [feedback, setFeedback] = useState("");
  useEffect(() => { if (feedback) window.scrollTo({ top: 0, behavior: "instant" }); }, [feedback]);
  // A single stacked mobile-derived presentation at every width, not the supplied desktop exports.
  return <LocalizedContent><div data-admin-media-screen data-admin-workspace-screen className="min-h-screen bg-[#edf0f5] [overflow-wrap:anywhere]">
    <div className="relative mx-auto min-h-screen max-w-[1440px] bg-parchment lg:pl-60">
      <AdminWorkspaceChrome active="Media Library" skipLabel="Skip to media library content" onDeferred={(label) => setFeedback(adminDeferredMessage(label))} />
      <main id="admin-main" tabIndex={-1} className="mx-auto min-w-0 max-w-[620px] space-y-4 px-3 py-3 outline-none sm:px-5 sm:py-5">
        <div role="status" aria-label="Workspace feedback" aria-live="polite" aria-atomic="true" className={feedback ? "rounded-xl bg-[#eaf1ed] p-4 text-xs leading-6 text-heritage" : "sr-only"}>{feedback}</div>
        {children}
        <p className="px-2 py-3 text-center font-mono text-[10px] leading-6 text-[#414844]">Local prototype — no administrative changes are sent to a server.</p>
      </main>
    </div>
  </div></LocalizedContent>;
}
