"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState, useSyncExternalStore, type ReactNode, type RefObject } from "react";
import { Icon } from "@/components/icon";
import { pilotAreas, permissionChoices, type AccessErrors, type AccessFields, type PilotDistrict } from "@/lib/super-admin-preview";

export const superPanel = "min-w-0 rounded-[22px] border border-[#e5e8ee] bg-white p-4 shadow-[0_2px_6px_rgba(27,67,50,0.03)] sm:p-5";
export const superHeading = "font-serif text-xl font-semibold leading-7 text-heritage-deep";
export const superFocus = "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta";
export const superButton = `flex min-h-12 min-w-0 items-center justify-center gap-2 rounded-lg px-3 py-3 text-center text-sm font-semibold leading-6 ${superFocus}`;
export const superField = `min-h-12 w-full min-w-0 rounded-lg border border-[#dfe5eb] bg-[#eef2ff] p-3 text-sm leading-6 text-ink ${superFocus}`;
const subscribe = () => () => {};
export const useAccessPreviewReady = () => useSyncExternalStore(subscribe, () => true, () => false);
export function focusAccessElement(element: HTMLElement | null) {
  if (!element) return;
  element.focus({ preventScroll: true });
  if (element.closest("dialog")) { element.scrollIntoView({ block: "nearest", behavior: "instant" }); return; }
  const header = document.querySelector<HTMLElement>("[data-super-admin-screen] header");
  const height = header?.dataset.flowHeader === "true" ? 0 : header?.getBoundingClientRect().height ?? 120;
  window.scrollTo({ top: Math.max(0, window.scrollY + element.getBoundingClientRect().top - height - 16), behavior: "instant" });
}
const links = [{ label: "Dashboard", href: "/super-admin" }, { label: "Admin Access Requests", href: "/super-admin/requests" }, { label: "Administrators", href: "/super-admin/administrators" }] as const;
export function SuperAdminFrame({ active, children }: { active: typeof links[number]["label"]; children: ReactNode }) {
  const [menuOpen, setMenuOpen] = useState(false);
  const toggleRef = useRef<HTMLButtonElement>(null);
  const headerRef = useRef<HTMLElement>(null);
  useEffect(() => {
    const root = document.documentElement;
    const previous = root.style.getPropertyValue("--super-admin-header-height");
    const measure = () => {
      const header = headerRef.current;
      if (!header) return;
      const height = header.getBoundingClientRect().height;
      // Large text or a short keyboard viewport must not leave a tiny usable
      // area between pinned navigation and form actions. Let oversized chrome
      // scroll naturally; the menu and all destinations remain available.
      const flow = height > window.innerHeight * .35;
      header.dataset.flowHeader = String(flow);
      root.style.setProperty("--super-admin-header-height", `${flow ? 0 : height}px`);
    };
    const observer = new ResizeObserver(measure);
    if (headerRef.current) observer.observe(headerRef.current);
    measure();
    window.addEventListener("resize", measure);
    return () => { observer.disconnect(); window.removeEventListener("resize", measure); if (previous) root.style.setProperty("--super-admin-header-height", previous); else root.style.removeProperty("--super-admin-header-height"); };
  }, []);
  const closeMenu = () => { setMenuOpen(false); toggleRef.current?.focus(); };
  const nav = (menu: boolean) => <nav aria-label={menu ? "Super Admin menu" : "Super Admin navigation"} className={menu ? "space-y-1" : "flex min-w-0 flex-wrap gap-1"}>{links.map((link) => <Link key={link.href} href={link.href} onClick={() => { if (menu) closeMenu(); }} aria-current={link.label === active ? "page" : undefined} className={`flex min-h-12 min-w-0 items-center rounded-lg px-2 py-2 text-xs leading-6 ${superFocus} ${menu ? "w-full" : ""} ${link.label === active ? "bg-heritage font-semibold text-white" : "text-[#414844] hover:bg-[#e0e8fc]"}`}>{link.label}</Link>)}</nav>;
  return <LocalizedContent><div data-super-admin-screen data-admin-workspace-screen className="min-h-screen bg-[#edf0f5] [overflow-wrap:anywhere]">
    <div className="mx-auto min-h-screen max-w-[620px] bg-parchment">
      <a href="#super-main" className={`sr-only z-[70] rounded-lg bg-white p-3 text-sm font-semibold text-heritage focus:not-sr-only focus:fixed focus:left-4 focus:top-4 ${superFocus}`}>Skip to Super Admin content</a>
      <header ref={headerRef} onKeyDown={(event) => { if (event.key === "Escape" && menuOpen) { event.preventDefault(); closeMenu(); } }} className="sticky top-0 z-40 border-b border-[#e5e8ee] bg-white/95 px-3 py-2 backdrop-blur-md sm:px-5">
        <div className="flex min-w-0 items-center justify-between gap-2"><Link href="/" className={`flex min-h-12 min-w-0 items-center gap-2 rounded-lg ${superFocus}`}><Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={36} height={36} priority className="h-8 w-8 shrink-0 object-contain" /><span className="min-w-0"><span className="block font-serif text-[13px] font-semibold leading-5 text-heritage">Digital Heritage Ecosystem</span><span className="block text-[10px] leading-5 text-[#414844]">Super Admin Workspace</span></span></Link><button ref={toggleRef} type="button" aria-label={menuOpen ? "Close Super Admin menu" : "Open Super Admin menu"} aria-expanded={menuOpen} aria-controls={menuOpen ? "super-admin-menu" : undefined} onClick={() => setMenuOpen((value) => !value)} className={`grid h-12 w-12 shrink-0 place-items-center rounded-lg text-heritage hover:bg-[#eef2ff] ${superFocus}`}><Icon name={menuOpen ? "x" : "menu"} className="h-6 w-6" /></button></div>
        <div className="flex min-w-0 flex-wrap items-center justify-between gap-1"><Link href="/" className={`flex min-h-12 items-center gap-1.5 rounded-lg text-xs leading-6 text-[#414844] ${superFocus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" />Back to Citizen App</Link><span className="rounded bg-[#e0e8fc] px-2 py-1 font-mono text-[10px] leading-5 text-heritage">Sylhet Pilot</span></div>
        {menuOpen ? <div id="super-admin-menu" className="max-h-[40dvh] overflow-y-auto rounded-xl bg-[#eef2ff] p-2">{nav(true)}</div> : nav(false)}
      </header>
      <main id="super-main" tabIndex={-1} className="min-w-0 space-y-5 px-3 py-4 outline-none sm:px-5">
        <aside aria-label="Access management notice" className="flex min-w-0 items-start gap-2 rounded-xl bg-[#e6edfc] p-3 text-xs leading-6 text-[#414844]"><Icon name="shield" className="mt-1 h-4 w-4 shrink-0 text-[#a23e18]" /><p><span className="font-semibold">Access management not connected.</span> People, requests and assignments shown below are illustrative examples.</p></aside>
        {children}
        <p className="px-2 py-4 text-center font-mono text-[10px] leading-6 text-[#414844]">Local prototype — no access or permissions are changed.</p>
      </main>
    </div>
  </div></LocalizedContent>;
}
export function SuperTitle({ title, bangla, children }: { title: string; bangla: string; children?: ReactNode }) { return <LocalizedContent><section className="space-y-2"><h1 className="font-serif text-[23px] font-bold leading-8 text-heritage-deep">{title}</h1><p lang="bn" className="font-bangla text-sm leading-7 text-[#a23e18]">{bangla}</p>{children && <p className="text-sm leading-7 text-[#414844]">{children}</p>}</section></LocalizedContent>; }
export function ExampleBadge({ administrator = false }: { administrator?: boolean }) { return <LocalizedContent><span className="inline-block max-w-full rounded bg-[#e0e8fc] px-2 py-1 font-mono text-[10px] leading-5 text-[#414844]">{administrator ? "Illustrative administrator" : "Illustrative request"}</span></LocalizedContent>; }
export function AccessError({ id, message }: { id: string; message?: string }) { return <LocalizedContent>{message ? <p id={id} role="alert" className="mt-1 text-xs leading-6 text-[#93000a]">{message}</p> : null}</LocalizedContent>; }
export function ScopeEditor({ fields, setDistrict, setUpazila, errors, districtRef, upazilaRef }: { fields: AccessFields; setDistrict: (value: PilotDistrict | "") => void; setUpazila: (value: string) => void; errors: AccessErrors; districtRef: RefObject<HTMLSelectElement | null>; upazilaRef: RefObject<HTMLSelectElement | null> }) {
  return <LocalizedContent><section aria-labelledby="proposed-scope-title" className={`${superPanel} space-y-4`}><h2 id="proposed-scope-title" className={superHeading}>Proposed Geographic Scope</h2><p className="text-xs leading-6 text-[#414844]">Only selected pilot locations are available. Requested scope is never assumed.</p><div><p className="mb-1 text-sm font-semibold leading-6 text-heritage">Division (read-only)</p><p className="rounded-lg bg-[#eef2ff] p-3 text-sm leading-6">Sylhet Division</p></div><div><label htmlFor="proposed-district" className="mb-1 block text-sm font-semibold leading-6 text-heritage">District</label><select ref={districtRef} id="proposed-district" className={superField} value={fields.district} onChange={(event) => setDistrict(event.target.value as PilotDistrict | "")} aria-invalid={!!errors.district} aria-describedby={errors.district ? "district-error" : undefined}><option value="">Choose a district</option>{Object.keys(pilotAreas).map((district) => <option key={district}>{district}</option>)}</select><AccessError id="district-error" message={errors.district} /></div><div><label htmlFor="proposed-upazila" className="mb-1 block text-sm font-semibold leading-6 text-heritage">Upazila</label><select ref={upazilaRef} id="proposed-upazila" className={superField} value={fields.upazila} onChange={(event) => setUpazila(event.target.value)} disabled={!fields.district} aria-invalid={!!errors.upazila} aria-describedby={`upazila-note${errors.upazila ? " upazila-error" : ""}`}><option value="">Choose an upazila</option>{fields.district && pilotAreas[fields.district].map((upazila) => <option key={upazila}>{upazila}</option>)}</select><p id="upazila-note" className="mt-1 text-xs leading-6 text-[#59615c]">Changing district clears an incompatible upazila.</p><AccessError id="upazila-error" message={errors.upazila} /></div></section></LocalizedContent>;
}
export function PermissionEditor({ fields, update }: { fields: AccessFields; update: (permissions: AccessFields["permissions"]) => void }) { return <LocalizedContent><section aria-labelledby="proposed-permissions-title" className={`${superPanel} space-y-3`}><h2 id="proposed-permissions-title" className={superHeading}>Proposed Permissions</h2><fieldset className="min-w-0 space-y-2"><legend className="sr-only">Example permissions</legend>{permissionChoices.map((permission) => <label key={permission} className="flex min-h-12 min-w-0 cursor-pointer items-start gap-3 rounded-lg bg-[#eef2ff] p-3 text-sm leading-6 text-ink"><input className="mt-1 h-5 w-5 shrink-0 accent-[#a23e18]" type="checkbox" checked={fields.permissions.includes(permission)} onChange={(event) => update(event.target.checked ? [...fields.permissions, permission] : fields.permissions.filter((value) => value !== permission))} /><span className="min-w-0">{permission}</span></label>)}</fieldset><p className="text-xs leading-6 text-[#414844]">These are illustrative permission choices, not a connected authorization policy. No permissions are automatically enabled.</p></section></LocalizedContent>; }
export function NotesEditor({ administrator, notes, update }: { administrator: boolean; notes: string; update: (value: string) => void }) { return <LocalizedContent><section className={`${superPanel} space-y-3`}><h2 className={superHeading}>{administrator ? "Change Notes" : "Review Notes"}</h2><label htmlFor="access-notes" className="block text-sm leading-6 text-[#414844]">{administrator ? "Change Notes (optional)" : "Review Notes (optional)"}</label><textarea id="access-notes" className={`${superField} min-h-28 resize-y`} rows={4} value={notes} onChange={(event) => update(event.target.value)} /></section></LocalizedContent>; }
export function AccessFallback({ administrator }: { administrator: boolean }) { return <LocalizedContent><SuperAdminFrame active={administrator ? "Administrators" : "Admin Access Requests"}><SuperTitle title={administrator ? "Example administrator not found" : "Example request not found"} bangla="উদাহরণ পাওয়া যায়নি">This URL does not identify an illustrative example.</SuperTitle><Link href={administrator ? "/super-admin/administrators" : "/super-admin/requests"} className={`${superButton} bg-heritage text-white`}>{administrator ? "Back to Administrators" : "Back to Requests"}</Link></SuperAdminFrame></LocalizedContent>; }
