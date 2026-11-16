"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useState } from "react";
import { Icon, type IconName } from "@/components/icon";

const navItems: { label: string; icon: IconName; href?: string }[] = [
  { label: "Explore", icon: "home", href: "/" },
  { label: "Places", icon: "building", href: "/places" },
  { label: "Map", icon: "map" },
  { label: "Add", icon: "plus", href: "/add" },
  { label: "Registry", icon: "archive", href: "/registry" },
];

// Navigation only: the profile never reads or writes drafts, bookmarks,
// account details, contribution counts, or authentication state.
const workspaceLinks: { title: string; description: string; href: string; icon: IconName }[] = [
  { title: "Saved Heritage", description: "Revisit heritage records saved on this device.", href: "/registry", icon: "bookmark" },
  { title: "My Submissions", description: "Continue your local heritage draft.", href: "/my-submissions", icon: "edit" },
  { title: "Submission Status", description: "View the pilot tracking state and illustrative workflow.", href: "/submission-status", icon: "archive" },
];

const focusClasses = "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta";

export function UserProfileScreen() {
  const [toast, setToast] = useState("");

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 3000);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const deferMap = () => setToast("Map will be available in a later build step.");

  return (
    <LocalizedContent><div data-profile-screen className="min-h-screen bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1180px] bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-18 items-center justify-between gap-2 px-3 py-2.5 sm:px-5 lg:px-8">
            <div className="flex min-w-0 items-center gap-1.5">
              <Link href="/" aria-label="Back to Explore" className={`grid h-12 w-12 shrink-0 place-items-center rounded-xl text-[#344039] hover:bg-[#f2f4f3] ${focusClasses}`}>
                <Icon name="arrow-left" className="h-5 w-5" />
              </Link>
              <Link href="/" className={`flex min-w-0 items-center gap-2 rounded-lg ${focusClasses}`}>
                <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={40} height={40} className="h-9 w-9 shrink-0 object-contain" priority />
                <span className="min-w-0 [overflow-wrap:anywhere]">
                  <span className="block text-[13px] font-bold leading-[18px] text-heritage sm:text-[15px]">Digital Heritage Ecosystem</span>
                  <span className="block text-[10px] font-semibold leading-4 text-terracotta">User Profile</span>
                </span>
              </Link>
            </div>
            <nav aria-label="Primary" className="hidden shrink-0 items-center gap-1 md:flex">
              {navItems.map((item) => item.href ? (
                <Link key={item.label} href={item.href} className={`flex min-h-12 items-center rounded-lg px-2.5 text-xs font-semibold text-[#626963] hover:bg-[#f3f5f4] lg:px-3 lg:text-sm ${focusClasses}`}>{item.label}</Link>
              ) : (
                <button key={item.label} type="button" onClick={deferMap} className={`min-h-12 rounded-lg px-2.5 text-[#626963] hover:bg-[#f3f5f4] lg:px-3 ${focusClasses}`}><span className="text-xs lg:text-sm">{item.label}</span></button>
              ))}
            </nav>
            <span aria-hidden="true" className="grid h-12 w-12 shrink-0 place-items-center rounded-xl bg-[#0d2f23] text-white"><Icon name="user" className="h-5 w-5" /></span>
          </div>
          <div className="flex min-h-9 flex-wrap items-center justify-between gap-1 border-t border-[#f0f1f0] px-4 py-1.5 text-[10px] sm:px-6 lg:px-9">
            <span className="flex items-center gap-1.5 font-mono font-semibold uppercase tracking-[0.06em] text-terracotta"><Icon name="location" className="h-3.5 w-3.5" />Sylhet pilot</span>
            <span className="font-semibold text-[#536059]">Local prototype</span>
          </div>
        </header>

        <main className="mx-auto min-w-0 max-w-[980px] space-y-5 px-3 pb-[calc(7rem+env(safe-area-inset-bottom))] pt-3 [overflow-wrap:anywhere] sm:px-5 md:pb-10 lg:px-8">
          <section aria-labelledby="profile-title" className="relative overflow-hidden rounded-[22px] border-t-[3px] border-terracotta bg-heritage p-5 text-white shadow-[0_10px_28px_rgba(27,67,50,0.14)] sm:p-6">
            <div aria-hidden="true" className="pointer-events-none absolute -bottom-10 -right-6 grid h-40 w-40 place-items-center rounded-full border border-white/10"><Icon name="compass" className="h-24 w-24 text-white/10" /></div>
            <div className="relative">
              <span className="inline-flex rounded-md bg-white/10 px-2 py-1 font-mono text-[9px] font-semibold uppercase tracking-[0.08em] text-[#c1ecd4]">Citizen workspace</span>
              <h1 id="profile-title" className="mt-2 font-serif text-[26px] font-bold leading-tight sm:text-3xl">User Profile</h1>
              <p lang="bn" className="font-bangla mt-1 text-lg leading-7 text-[#c1ecd4]">ব্যবহারকারীর প্রোফাইল</p>
              <p className="mt-2 max-w-xl text-xs leading-6 text-[#e8f2ec] sm:text-sm">Access your saved heritage and local contribution workspace.</p>
            </div>
          </section>

          <section aria-labelledby="account-connection-title" className="rounded-[22px] border border-[#e0e5e1] bg-white px-5 py-6 text-center shadow-[0_4px_18px_rgba(27,67,50,0.05)] sm:p-7">
            <span aria-hidden="true" className="mx-auto grid h-16 w-16 place-items-center rounded-2xl bg-[#edf2ef] text-heritage"><Icon name="user" className="h-8 w-8" /></span>
            <h2 id="account-connection-title" className="mt-4 font-serif text-xl font-bold leading-7 text-heritage">Account not connected</h2>
            <p className="mx-auto mt-2 max-w-lg text-xs leading-6 text-[#59615c] sm:text-sm">Accounts and sign-in are not connected in this pilot. You can still browse heritage, save records, and prepare a local draft.</p>
            <Link href="/auth" aria-describedby="profile-auth-feedback" className={`mx-auto mt-4 flex min-h-12 w-full max-w-sm items-center justify-center gap-2 rounded-xl bg-[#f0f3f8] px-4 py-2 text-xs font-semibold text-heritage hover:bg-[#e7ede8] sm:w-auto sm:px-6 ${focusClasses}`}>
              <Icon name="user" className="h-4 w-4 shrink-0" />Sign In / Register
            </Link>
            <p id="profile-auth-feedback" className="mx-auto mt-2 max-w-lg text-[11px] leading-6 text-[#59615c]">Prototype preview — authentication not connected.</p>
          </section>

          <section aria-labelledby="profile-workspace-title" className="min-w-0 space-y-3">
            <div className="px-1">
              <h2 id="profile-workspace-title" className="font-serif text-xl font-bold leading-7 text-heritage">Your Workspace</h2>
              <p className="mt-1 text-xs leading-5 text-[#59615c]">Local browser activity</p>
            </div>
            <div className="grid min-w-0 gap-2.5 lg:grid-cols-3">
              {workspaceLinks.map((item) => (
                <Link key={item.href} href={item.href} className={`group flex min-h-24 min-w-0 items-center gap-3 rounded-[22px] border border-[#e0e5e1] bg-white p-4 shadow-[0_4px_18px_rgba(27,67,50,0.05)] hover:bg-[#f0f5f1] lg:items-start ${focusClasses}`}>
                  <span className="grid h-12 w-12 shrink-0 place-items-center rounded-xl bg-[#c1ecd4] text-heritage"><Icon name={item.icon} className="h-5 w-5" /></span>
                  <span className="min-w-0 flex-1">
                    <span className="block font-serif text-lg font-bold leading-7 text-[#1b2430]">{item.title}</span>
                    <span className="mt-1 block text-xs leading-6 text-[#59615c]">{item.description}</span>
                  </span>
                  <Icon name="chevron-right" className="h-5 w-5 shrink-0 text-[#69756d] lg:mt-3" />
                </Link>
              ))}
            </div>
          </section>

          <section aria-labelledby="profile-admin-request-title" className="rounded-[22px] border border-[#dce5df] bg-[#eaf1ed] p-4 sm:p-5">
            <h2 id="profile-admin-request-title" className="font-serif text-xl font-bold leading-7 text-heritage">Support local heritage</h2>
            <p className="mt-2 text-xs leading-6 text-[#4f5d54] sm:text-sm">Explore the admin request form. Only Super Admin can approve access and assign permissions.</p>
            <Link href="/request-admin" className={`mt-3 flex min-h-12 items-center justify-center gap-2 rounded-xl bg-white px-4 py-2 text-xs font-semibold leading-6 text-heritage hover:bg-heritage-soft ${focusClasses}`}>
              <Icon name="shield" className="h-4 w-4 shrink-0" /><span>Request to Become Admin</span>
            </Link>
            <p className="mt-2 text-[11px] leading-6 text-[#59615c]">Prototype preview — requests are not sent.</p>
            <Link href="/admin" aria-describedby="profile-admin-preview-note" className={`mt-3 flex min-h-12 items-center justify-center gap-2 rounded-xl border border-[#d0dfd5] bg-white px-4 py-2 text-xs font-semibold leading-6 text-heritage hover:bg-heritage-soft ${focusClasses}`}><Icon name="dashboard" className="h-4 w-4 shrink-0" /><span>Admin Workspace Preview</span></Link>
            <p id="profile-admin-preview-note" className="mt-2 text-[11px] leading-6 text-[#59615c]">View the disconnected dashboard. This does not grant admin access.</p>
            <Link href="/super-admin" aria-describedby="profile-super-admin-preview-note" className={`mt-3 flex min-h-12 items-center justify-center gap-2 rounded-xl border border-[#d0dfd5] bg-white px-4 py-2 text-xs font-semibold leading-6 text-heritage hover:bg-heritage-soft ${focusClasses}`}><Icon name="shield" className="h-4 w-4 shrink-0" /><span>Super Admin Workspace Preview</span></Link>
            <p id="profile-super-admin-preview-note" className="mt-2 text-[11px] leading-6 text-[#59615c]">View illustrative access-management screens. This does not grant Super Admin access.</p>
          </section>

          <aside aria-labelledby="local-profile-notice" className="flex min-w-0 items-start gap-3 rounded-[22px] border border-[#dce5df] bg-[#eaf1ed] p-4 sm:p-5">
            <span className="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-[#dde9e0] text-heritage"><Icon name="book-open" className="h-5 w-5" /></span>
            <div className="min-w-0">
              <h2 id="local-profile-notice" className="text-xs font-bold leading-5 text-heritage">On this device</h2>
              <p className="mt-1 text-xs leading-6 text-[#4f5d54] sm:text-sm">Saved heritage and drafts are local to this browser. They are not synced across devices. Submission tracking is not connected.</p>
            </div>
          </aside>
        </main>

        <nav aria-label="Mobile primary" className="fixed inset-x-3 bottom-[max(0.5rem,env(safe-area-inset-bottom))] z-30 mx-auto flex max-w-[430px] items-stretch rounded-2xl border border-[#e2e6e3] bg-white/96 p-1.5 shadow-[0_12px_30px_rgba(22,35,28,0.14)] backdrop-blur-md md:hidden">
          {navItems.map((item) => item.href ? (
            <Link key={item.label} href={item.href} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 font-medium text-[#626963] hover:bg-[#f3f5f4] ${focusClasses}`}>
              <span className="grid h-7 w-7 place-items-center rounded-full"><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>
              <span className="block max-w-full text-center text-[9px] leading-4 [overflow-wrap:anywhere]">{item.label}</span>
            </Link>
          ) : (
            <button key={item.label} type="button" onClick={deferMap} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[#626963] hover:bg-[#f3f5f4] ${focusClasses}`}>
              <span className="grid h-7 w-7 place-items-center rounded-full"><Icon name={item.icon} className="h-[18px] w-[18px]" /></span>
              <span className="block max-w-full text-center text-[9px] leading-4 [overflow-wrap:anywhere]">{item.label}</span>
            </button>
          ))}
        </nav>
      </div>
      <div role="status" aria-label="Pilot feedback" aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-[calc(8rem+env(safe-area-inset-bottom))] z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs font-semibold leading-5 text-white shadow-xl transition-opacity md:bottom-6 ${toast ? "opacity-100" : "opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
