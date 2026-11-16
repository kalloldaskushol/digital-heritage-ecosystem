"use client";

import { LocalizedContent, Literal } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState, useSyncExternalStore, type FormEvent, type ReactNode } from "react";
import { Icon, type IconName } from "@/components/icon";

// This is an in-memory form preview, not an application, identity or permission
// record. It never reads/writes device storage or calls an authentication API.
type District = "Sylhet" | "Moulvibazar";
type RequestFields = {
  fullName: string;
  email: string;
  background: string;
  district: District;
  upazila: string;
  acknowledgement: boolean;
};
type RequiredField = "fullName" | "email" | "upazila" | "acknowledgement";
type Errors = Partial<Record<RequiredField, string>>;
const pilotUpazilas: Record<District, { value: string; bangla: string }[]> = {
  Sylhet: [{ value: "Sylhet Sadar", bangla: "সিলেট সদর" }, { value: "Jaintiapur", bangla: "জৈন্তাপুর" }],
  Moulvibazar: [{ value: "Kulaura", bangla: "কুলাউড়া" }],
};
const emptyFields: RequestFields = {
  fullName: "", email: "", background: "", district: "Sylhet", upazila: "",
  acknowledgement: false,
};
const requiredOrder: RequiredField[] = ["fullName", "email", "upazila", "acknowledgement"];
const acknowledgement = "I understand that only Super Admin can approve access and assign my scope and permissions.";
const resultMessage = "Admin applications are not connected in this prototype. No request was sent and no permissions changed.";
const focus = "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta";
const card = "min-w-0 rounded-[22px] border border-[#e0e5e1] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.05)] sm:p-6";
const subscribe = () => () => {};
const clientReady = () => true;
const serverReady = () => false;
const navItems: { label: string; icon: IconName; href?: string }[] = [
  { label: "Explore", icon: "home", href: "/" },
  { label: "Places", icon: "building", href: "/places" },
  { label: "Map", icon: "map" },
  { label: "Add", icon: "plus", href: "/add" },
  { label: "Registry", icon: "archive", href: "/registry" },
];

function FormSection({ id, title, description, icon, children, tinted = false }: {
  id: string; title: string; description: string; icon: IconName; children: ReactNode; tinted?: boolean;
}) {
  return (
    <LocalizedContent><section aria-labelledby={id} className={`${card} space-y-4 ${tinted ? "!border-[#dce5df] !bg-[#eaf1ed]" : ""}`}>
      <div className="flex min-w-0 items-start gap-2.5">
        <span className={`mt-0.5 grid h-8 w-8 shrink-0 place-items-center rounded-lg ${tinted ? "bg-heritage text-white" : "bg-[#dde9e0] text-heritage"}`}><Icon name={icon} className="h-4 w-4" /></span>
        <div className="min-w-0"><h2 id={id} className="font-serif text-xl font-bold leading-7 text-heritage">{title}</h2><p className="mt-1 text-xs leading-5 text-[#59615c]">{description}</p></div>
      </div>
      {children}
    </section></LocalizedContent>
  );
}

export function AdminRequestScreen() {
  // Disable native submission before hydration; personal fields deliberately
  // have no name attributes, so a forced GET cannot serialize them into a URL.
  const ready = useSyncExternalStore(subscribe, clientReady, serverReady);
  const [fields, setFields] = useState<RequestFields>(emptyFields);
  const [errors, setErrors] = useState<Errors>({});
  const [preview, setPreview] = useState(false);
  const [toast, setToast] = useState("");
  const controls = useRef<Partial<Record<RequiredField, HTMLInputElement | HTMLSelectElement>>>({});
  const resultHeading = useRef<HTMLHeadingElement>(null);
  const editing = useRef(false);

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 3000);
    return () => window.clearTimeout(timer);
  }, [toast]);
  useEffect(() => {
    if (preview) resultHeading.current?.focus();
    else if (editing.current) { controls.current.fullName?.focus(); editing.current = false; }
  }, [preview]);

  const update = <K extends keyof RequestFields>(key: K, value: RequestFields[K]) => {
    setFields((current) => ({ ...current, [key]: value, ...(key === "district" ? { upazila: "" } : {}) }));
    setErrors((current) => { const next = { ...current }; delete next[key as RequiredField]; if (key === "district") delete next.upazila; return next; });
  };
  const submit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const next: Errors = {};
    if (!fields.fullName.trim()) next.fullName = "Please enter your full name.";
    if (!fields.email.trim()) next.email = "Please enter an email address.";
    else if ((controls.current.email as HTMLInputElement).validity.typeMismatch) next.email = "Please enter a valid email address.";
    if (!pilotUpazilas[fields.district].some((place) => place.value === fields.upazila)) next.upazila = "Please select a pilot upazila.";
    if (!fields.acknowledgement) next.acknowledgement = "Please acknowledge the Super Admin approval and permissions requirement.";
    setErrors(next);
    const first = requiredOrder.find((key) => next[key]);
    if (first) controls.current[first]?.focus();
    else setPreview(true);
  };
  const inputClass = (key: keyof RequestFields) => `min-h-12 w-full min-w-0 rounded-xl border px-3 py-2 text-base leading-6 text-ink placeholder:text-[#6e756f] focus:bg-white ${focus} ${errors[key as RequiredField] ? "border-[#b74026] bg-[#fff5f1]" : "border-[#e2e7e3] bg-[#f0f3f8]"}`;
  const errorProps = (key: RequiredField) => ({ "aria-invalid": Boolean(errors[key]), "aria-describedby": errors[key] ? `request-${key}-error` : undefined });
  const fieldError = (key: RequiredField) => errors[key] ? <p id={`request-${key}-error`} className="text-xs leading-6 text-[#8b2718]">{errors[key]}</p> : null;
  const label = (key: keyof RequestFields, text: string, required = false) => <label htmlFor={`request-${key}`} className="flex flex-wrap items-baseline justify-between gap-x-2 gap-y-1 text-xs font-semibold leading-5 text-[#344039]"><span>{text}</span><span className={`font-mono text-[9px] uppercase tracking-wide ${required ? "text-[#a23e18]" : "text-[#59615c]"}`}>{required ? "Required" : "Optional"}</span></label>;
  const back = <Link href="/profile" className={`flex min-h-12 items-center justify-center gap-2 rounded-xl bg-[#e9edf5] px-3 py-2 text-sm font-semibold leading-6 text-heritage hover:bg-heritage-soft ${focus}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" /><span>Back to User Profile</span></Link>;
  const deferMap = () => setToast("Map will be available in a later build step.");

  return (
    <LocalizedContent><div data-admin-request-screen className="min-h-screen bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1180px] bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-18 items-center justify-between gap-2 px-3 py-2.5 sm:px-5 lg:px-8">
            <div className="flex min-w-0 items-center gap-1.5">
              <Link href="/profile" aria-label="Back to User Profile" className={`grid h-12 w-12 shrink-0 place-items-center rounded-xl text-[#344039] hover:bg-[#f2f4f3] ${focus}`}><Icon name="arrow-left" className="h-5 w-5" /></Link>
              <Link href="/" className={`flex min-w-0 items-center gap-2 rounded-lg ${focus}`}>
                <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={40} height={40} className="h-9 w-9 shrink-0 object-contain" priority />
                <span className="min-w-0 [overflow-wrap:anywhere]"><span className="block text-[13px] font-bold leading-[18px] text-heritage sm:text-[15px]">Digital Heritage Ecosystem</span><span className="block text-[10px] font-semibold leading-4 text-terracotta">Request to Become Admin</span></span>
              </Link>
            </div>
            <nav aria-label="Primary" className="hidden shrink-0 items-center gap-1 md:flex">
              {navItems.map((item) => item.href ? <Link key={item.label} href={item.href} className={`flex min-h-12 items-center rounded-lg px-2.5 text-xs font-semibold lg:px-3 lg:text-sm ${item.label === "Add" ? "text-terracotta hover:bg-[#fff0ec]" : "text-[#626963] hover:bg-[#f3f5f4]"} ${focus}`}>{item.label}</Link> : <button key={item.label} type="button" onClick={deferMap} className={`min-h-12 rounded-lg px-2.5 text-[#626963] hover:bg-[#f3f5f4] lg:px-3 ${focus}`}><span className="text-xs lg:text-sm">{item.label}</span></button>)}
            </nav>
            <Link href="/profile" aria-label="Open profile" className={`grid h-12 w-12 shrink-0 place-items-center rounded-xl bg-[#0d2f23] text-white hover:bg-heritage ${focus}`}><Icon name="user" className="h-5 w-5" /></Link>
          </div>
          <div className="flex min-h-9 flex-wrap items-center justify-between gap-1 border-t border-[#f0f1f0] px-4 py-1.5 text-[10px] sm:px-6 lg:px-9"><span className="flex items-center gap-1.5 font-mono font-semibold uppercase tracking-[0.06em] text-terracotta"><Icon name="location" className="h-3.5 w-3.5" />Sylhet pilot</span><span className="font-semibold text-[#536059]">Local prototype</span></div>
        </header>

        <main className="mx-auto min-w-0 max-w-[600px] space-y-4 px-3 pb-[calc(7rem+env(safe-area-inset-bottom))] pt-3 [overflow-wrap:anywhere] sm:px-5 md:pb-10">
          <section aria-labelledby="admin-request-title" className="relative overflow-hidden rounded-[22px] border-t-[3px] border-terracotta bg-heritage p-5 text-white shadow-[0_10px_28px_rgba(27,67,50,0.14)] sm:p-6">
            <div aria-hidden="true" className="pointer-events-none absolute -bottom-8 -right-6 grid h-32 w-32 place-items-center rounded-full border border-white/10"><Icon name="edit" className="h-20 w-20 text-white/10" /></div>
            <div className="relative"><span className="inline-flex items-center gap-1.5 rounded-md bg-white/10 px-2 py-1 font-mono text-[9px] font-semibold uppercase tracking-[0.08em] text-[#c1ecd4]"><Icon name="shield" className="h-3.5 w-3.5" />Citizen stewardship</span><h1 id="admin-request-title" className="mt-2 font-serif text-[24px] font-bold leading-8 sm:text-[28px] sm:leading-9">Help preserve local heritage</h1><p lang="bn" className="font-bangla mt-1 text-lg leading-7 text-[#c1ecd4]">স্থানীয় ঐতিহ্য সংরক্ষণে অংশ নিন</p><p className="mt-2 text-xs leading-6 text-[#e8f2ec] sm:text-sm">Tell us about yourself and the area you would like to support.</p></div>
          </section>
          <aside aria-labelledby="admin-prototype-notice" className="flex items-start gap-3 rounded-[18px] border border-[#dce5df] bg-[#eaf1ed] p-4"><Icon name="book-open" className="mt-0.5 h-5 w-5 shrink-0 text-terracotta" /><div className="min-w-0"><h2 id="admin-prototype-notice" className="text-xs font-bold leading-5 text-heritage">Prototype preview</h2><p className="mt-1 text-xs leading-6 text-[#4f5d54]">This application form is a prototype. Requests are not sent, and no admin access is granted. Use example details only.</p></div></aside>

          {preview ? <>
            <section aria-labelledby="request-result-title" className={`${card} text-center`}>
              <span aria-hidden="true" className="mx-auto grid h-16 w-16 place-items-center rounded-2xl bg-[#e9edf5] text-heritage"><Icon name="archive" className="h-8 w-8" /></span>
              <h2 ref={resultHeading} tabIndex={-1} id="request-result-title" className={`mt-4 rounded-lg font-serif text-2xl font-bold leading-8 text-heritage ${focus}`}>Request not submitted</h2>
              <p role="status" aria-label="Admin request preview result" className="mt-3 text-sm leading-7 text-[#4f5d54]">{resultMessage}</p>
              <p className="mt-3 rounded-xl bg-[#eaf1ed] p-3 text-xs leading-6 text-[#4f5d54]">Only Super Admin can approve admin access and assign geographic scope and permissions.</p>
            </section>
            <section aria-labelledby="request-summary-title" className={`${card} space-y-4`}>
              <div className="flex flex-wrap items-start justify-between gap-2"><h2 id="request-summary-title" className="min-w-0 flex-1 basis-48 font-serif text-xl font-bold leading-7 text-heritage">Summary of Entered Request</h2><span className="rounded-md bg-[#e9edf5] px-2 py-1 font-mono text-[10px] leading-5 text-[#536059]">Read-only preview</span></div>
              <dl className="space-y-3">
                {[{ label: "Applicant Name", value: fields.fullName.trim() }, { label: "Preferred Geographic Scope", value: `Sylhet Division · ${fields.district} District · ${fields.upazila} Upazila` }].map((entry) => <div key={entry.label} className="min-w-0 rounded-xl bg-[#f0f3f8] p-3"><dt className="text-xs leading-5 text-[#59615c]">{entry.label}</dt><dd className="mt-1 whitespace-pre-wrap text-sm leading-7 text-ink">{entry.label === "Applicant Name" ? <Literal>{entry.value}</Literal> : entry.value}</dd></div>)}
                <div className="rounded-xl bg-[#eaf1ed] p-3"><dt className="text-xs leading-5 text-[#59615c]">Preview state</dt><dd className="mt-1 font-mono text-xs leading-6 text-[#a23e18]">Prototype preview — Not submitted</dd></div>
              </dl>
            </section>
            <div className="space-y-3"><button type="button" onClick={() => { editing.current = true; setPreview(false); }} className={`flex min-h-12 w-full items-center justify-center gap-2 rounded-xl bg-heritage px-4 py-3 text-sm font-semibold leading-6 text-white hover:bg-heritage-deep ${focus}`}><Icon name="edit" className="h-5 w-5 shrink-0" /><span>Edit Request Details</span></button>{back}<p className="text-center text-xs leading-6 text-[#59615c]">This preview is not saved. Leaving or reloading clears the entered details.</p></div>
          </> : <form aria-label="Admin request preview" noValidate autoComplete="off" onSubmit={submit}>
            <fieldset disabled={!ready} className="min-w-0 space-y-4">
              <legend className="sr-only">Admin request preview fields</legend>
              {Object.keys(errors).length > 0 ? <div role="alert" className="rounded-[18px] border border-[#e8c2b8] bg-[#fff1ed] p-4 text-xs leading-6 text-[#8b2718]"><p className="font-bold">Check the highlighted fields before previewing your request.</p><p>No request was sent and no permissions changed.</p></div> : null}
              <FormSection id="applicant-title" title="Applicant Details" description="Use example contact details for this preview." icon="user">
                <div className="space-y-1.5">{label("fullName", "Full Name", true)}<input ref={(node) => { if (node) controls.current.fullName = node; }} id="request-fullName" type="text" required autoComplete="off" value={fields.fullName} onChange={(event) => update("fullName", event.target.value)} placeholder="Example name" className={inputClass("fullName")} {...errorProps("fullName")} />{fieldError("fullName")}</div>
                <div className="space-y-1.5">{label("email", "Email Address", true)}<input ref={(node) => { if (node) controls.current.email = node; }} id="request-email" type="email" inputMode="email" required autoComplete="off" autoCapitalize="none" spellCheck={false} value={fields.email} onChange={(event) => update("email", event.target.value)} placeholder="name@example.com" className={inputClass("email")} {...errorProps("email")} />{fieldError("email")}</div>
                <div className="space-y-1.5">{label("background", "Background or Community Connection")}<input id="request-background" type="text" autoComplete="off" value={fields.background} onChange={(event) => update("background", event.target.value)} placeholder="Local researcher, educator or heritage enthusiast" className={inputClass("background")} /></div>
              </FormSection>
              <FormSection id="scope-title" title="Preferred Geographic Scope" description="Selected pilot locations within Sylhet Division." icon="location">
                <div className="space-y-1.5"><p className="text-xs font-semibold leading-5 text-[#344039]">Division</p><div className="flex min-h-12 flex-wrap items-center justify-between gap-2 rounded-xl bg-[#e9edf5] px-3 py-2"><span className="flex min-w-0 items-center gap-2 text-sm font-semibold leading-6 text-heritage"><Icon name="building" className="h-5 w-5 shrink-0" /><span>Sylhet Division <span lang="bn" className="font-bangla">(সিলেট বিভাগ)</span></span></span><span className="rounded bg-white px-2 py-1 font-mono text-[9px] uppercase leading-5 text-[#59615c]">Pilot scope</span></div></div>
                <fieldset className="min-w-0 space-y-1.5"><legend className="mb-1.5 text-xs font-semibold leading-5 text-[#344039]">District</legend><div className="grid min-w-0 grid-cols-2 gap-2">{(["Sylhet", "Moulvibazar"] as const).map((district) => <label key={district} className={`flex min-h-12 min-w-0 cursor-pointer items-center justify-center gap-1.5 rounded-xl border px-2 py-2 text-center text-xs font-semibold leading-6 has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-offset-2 has-[:focus-visible]:outline-terracotta ${fields.district === district ? "border-heritage bg-heritage text-white" : "border-[#e2e7e3] bg-[#f0f3f8] text-[#344039]"}`}><input type="radio" name="pilot-district" value={district} checked={fields.district === district} onChange={() => update("district", district)} className="sr-only" /><Icon name="building" className="h-4 w-4 shrink-0" /><span className="min-w-0 [overflow-wrap:anywhere]">{district}</span></label>)}</div></fieldset>
                <div className="space-y-1.5">{label("upazila", "Upazila", true)}<div className="relative"><select ref={(node) => { if (node) controls.current.upazila = node; }} id="request-upazila" required value={fields.upazila} onChange={(event) => update("upazila", event.target.value)} className={`${inputClass("upazila")} appearance-none pr-9`} {...errorProps("upazila")} aria-describedby={`${errors.upazila ? "request-upazila-error " : ""}pilot-scope-guidance`}><option value="">Select a pilot upazila</option>{pilotUpazilas[fields.district].map((place) => <option key={place.value} value={place.value}>{place.value} ({place.bangla})</option>)}</select><Icon name="chevron-down" className="pointer-events-none absolute right-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#59615c]" /></div>{fieldError("upazila")}</div>
                <div id="pilot-scope-guidance" className="flex items-start gap-2.5 rounded-xl bg-[#e9edf5] p-3"><Icon name="location" className="mt-1 h-4 w-4 shrink-0 text-[#a23e18]" /><div className="min-w-0"><p className="font-mono text-[9px] font-semibold uppercase leading-5 tracking-wide text-[#a23e18]">Pilot scope boundaries</p><p className="mt-1 text-xs leading-6 text-[#4f5d54]">These are selected pilot locations, not a complete geographic directory.</p><p className="mt-1 text-xs leading-6 text-[#4f5d54]">Your preferred area is a request, not an assigned permission.</p></div></div>
              </FormSection>
              <FormSection id="responsibilities-title" title="Administrative Responsibilities" description="Responsible heritage stewardship." icon="shield" tinted>
                <ul className="space-y-2.5">{[
                  { icon: "check", text: "Review contributions carefully." },
                  { icon: "shield", text: "Respect community privacy and sensitive cultural information." },
                  { icon: "location", text: "Work only within assigned geographic scope and permissions." },
                  { icon: "book-open", text: "Do not publish unverified claims automatically." },
                ].map((entry) => <li key={entry.text} className="flex items-start gap-2.5 text-xs leading-6 text-[#344039]"><Icon name={entry.icon as IconName} className="mt-1 h-4 w-4 shrink-0 text-heritage" /><span>{entry.text}</span></li>)}</ul>
                <div className="space-y-1.5"><label className={`flex min-h-12 cursor-pointer items-start gap-3 rounded-xl border bg-white p-3 text-xs font-semibold leading-6 text-[#344039] ${errors.acknowledgement ? "border-[#b74026]" : "border-[#e0e5e1]"}`}><input ref={(node) => { if (node) controls.current.acknowledgement = node; }} id="request-acknowledgement" type="checkbox" required checked={fields.acknowledgement} onChange={(event) => update("acknowledgement", event.target.checked)} className={`mt-1 h-5 w-5 shrink-0 accent-heritage ${focus}`} {...errorProps("acknowledgement")} /><span>{acknowledgement}</span></label>{fieldError("acknowledgement")}</div>
              </FormSection>
              <div className="space-y-3 pt-1"><button type="submit" className={`flex min-h-12 w-full items-center justify-center gap-2 rounded-xl bg-[#a23e18] px-4 py-3 text-sm font-semibold leading-6 text-white hover:bg-[#822801] disabled:opacity-60 ${focus}`}><Icon name="check" className="h-5 w-5 shrink-0" /><span>Preview Request</span></button><p className="text-center font-mono text-[10px] leading-5 text-[#59615c]">Prototype preview — Nothing is sent to a server.</p>{back}</div>
            </fieldset>
            {!ready ? <p className="mt-3 text-xs leading-6 text-[#8b2718]">This form preview needs JavaScript. No request can be submitted.</p> : null}
          </form>}
        </main>
        <nav aria-label="Mobile primary" className="fixed inset-x-3 bottom-[max(0.5rem,env(safe-area-inset-bottom))] z-30 mx-auto flex max-w-[430px] items-stretch rounded-2xl border border-[#e2e6e3] bg-white/96 p-1.5 shadow-[0_12px_30px_rgba(22,35,28,0.14)] backdrop-blur-md md:hidden">
          {navItems.map((item) => item.href ? <Link key={item.label} href={item.href} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 font-medium ${item.label === "Add" ? "text-terracotta" : "text-[#626963] hover:bg-[#f3f5f4]"} ${focus}`}><span className={`grid h-7 w-7 place-items-center rounded-full ${item.label === "Add" ? "bg-[#fff0ec]" : ""}`}><Icon name={item.icon} className="h-[18px] w-[18px]" /></span><span className="block max-w-full text-center text-[9px] leading-4 [overflow-wrap:anywhere]">{item.label}</span></Link> : <button key={item.label} type="button" onClick={deferMap} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[#626963] hover:bg-[#f3f5f4] ${focus}`}><span className="grid h-7 w-7 place-items-center rounded-full"><Icon name={item.icon} className="h-[18px] w-[18px]" /></span><span className="block max-w-full text-center text-[9px] leading-4 [overflow-wrap:anywhere]">{item.label}</span></button>)}
        </nav>
      </div>
      <div role="status" aria-label="Pilot feedback" aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-[calc(8rem+env(safe-area-inset-bottom))] z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs font-semibold leading-5 text-white shadow-xl transition-opacity md:bottom-6 ${toast ? "opacity-100" : "opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
