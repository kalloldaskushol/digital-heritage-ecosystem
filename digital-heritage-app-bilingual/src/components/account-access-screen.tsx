"use client";

import { LocalizedContent } from '@/components/language-provider';
import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState, useSyncExternalStore, type FormEvent, type KeyboardEvent } from "react";
import { Icon, type IconName } from "@/components/icon";

type AccountMode = "signin" | "register";
type FieldKey = "fullName" | "email" | "password" | "confirmation";
type FieldErrors = Partial<Record<FieldKey, string>>;

const navItems: { label: string; icon: IconName; href?: string }[] = [
  { label: "Explore", icon: "home", href: "/" },
  { label: "Places", icon: "building", href: "/places" },
  { label: "Map", icon: "map" },
  { label: "Add", icon: "plus", href: "/add" },
  { label: "Registry", icon: "archive", href: "/registry" },
];
const focusClasses = "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-terracotta";
const resultMessage = "Authentication is not connected. No login or account creation occurred.";
const subscribeToReadiness = () => () => {};
const clientReady = () => true;
const serverReady = () => false;

function AuthPreviewForm({ mode }: { mode: AccountMode }) {
  // Disable the server-rendered form until its preventDefault handler is ready.
  // Inputs intentionally have no name attributes, preventing credential URL
  // serialization even if a native form submission is forced before hydration.
  // Sample input stays in the DOM only; it is never stored, logged, or sent.
  const ready = useSyncExternalStore(subscribeToReadiness, clientReady, serverReady);
  const [errors, setErrors] = useState<FieldErrors>({});
  const [visible, setVisible] = useState<Partial<Record<FieldKey, boolean>>>({});
  const [result, setResult] = useState(false);
  const fullNameRef = useRef<HTMLInputElement>(null);
  const emailRef = useRef<HTMLInputElement>(null);
  const passwordRef = useRef<HTMLInputElement>(null);
  const confirmationRef = useRef<HTMLInputElement>(null);
  const refs = { fullName: fullNameRef, email: emailRef, password: passwordRef, confirmation: confirmationRef };
  const fieldKeys: FieldKey[] = mode === "register" ? ["fullName", "email", "password", "confirmation"] : ["email", "password"];
  const labels: Record<FieldKey, string> = { fullName: "Full Name", email: "Email Address", password: "Password", confirmation: "Confirm Password" };

  const submitPreview = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setResult(false);
    const next: FieldErrors = {};
    if (mode === "register" && !fullNameRef.current?.value.trim()) next.fullName = "Please enter your full name.";
    if (!emailRef.current?.value.trim()) next.email = "Please enter an email address.";
    else if (emailRef.current.validity.typeMismatch) next.email = "Please enter a valid email address.";
    if (!passwordRef.current?.value) next.password = "Please enter a password.";
    if (mode === "register") {
      if (!confirmationRef.current?.value) next.confirmation = "Please confirm your password.";
      else if (passwordRef.current?.value !== confirmationRef.current.value) next.confirmation = "Passwords do not match.";
    }
    setErrors(next);
    const firstInvalid = fieldKeys.find((key) => next[key]);
    if (firstInvalid) { refs[firstInvalid].current?.focus(); return; }
    // Validation previews only. No API, server action, account or session exists.
    event.currentTarget.reset();
    setVisible({});
    setResult(true);
  };

  return (
    <LocalizedContent><section id="auth-panel" role="tabpanel" aria-labelledby={`auth-${mode}-tab`} className="min-w-0 rounded-[22px] border border-[#e0e5e1] bg-white p-5 shadow-[0_4px_18px_rgba(27,67,50,0.05)] sm:p-6">
      <h2 className="font-serif text-xl font-bold leading-7 text-heritage">{mode === "signin" ? "Sign In" : "Create Account"}</h2>
      <p className="mt-1 text-xs leading-6 text-[#59615c]">Use example details to preview the form.</p>
      <form aria-label={mode === "signin" ? "Sign In preview" : "Register preview"} noValidate autoComplete="off" onSubmit={submitPreview} className="mt-4 min-w-0">
        <fieldset disabled={!ready} className="min-w-0 space-y-4">
          <legend className="sr-only">{mode === "signin" ? "Sign In" : "Register"} preview fields</legend>
          {Object.keys(errors).length > 0 ? <p role="alert" className="rounded-xl border border-[#e8c2b8] bg-[#fff1ed] p-3 text-xs leading-6 text-[#8b2718]">Check the highlighted fields. No login or account creation occurred.</p> : null}
          {fieldKeys.map((key) => {
            const passwordField = key === "password" || key === "confirmation";
            const inputId = `auth-${mode}-${key}`;
            return (
              <div key={key} className="min-w-0 space-y-1.5">
                <label htmlFor={inputId} className="block text-xs font-semibold leading-5 text-[#344039]">{labels[key]}</label>
                <div className="relative min-w-0">
                  <input
                    ref={refs[key]}
                    id={inputId}
                    type={passwordField ? visible[key] ? "text" : "password" : key === "email" ? "email" : "text"}
                    required
                    autoComplete="off"
                    autoCapitalize={key === "fullName" ? "words" : "none"}
                    spellCheck={false}
                    inputMode={key === "email" ? "email" : undefined}
                    aria-invalid={Boolean(errors[key])}
                    aria-describedby={errors[key] ? `${inputId}-error` : undefined}
                    placeholder={key === "email" ? "name@example.com" : key === "fullName" ? "Example name" : "Example password"}
                    onInput={() => { setErrors((current) => { const next = { ...current }; delete next[key]; return next; }); setResult(false); }}
                    className={`min-h-12 w-full min-w-0 rounded-xl border px-3 py-2 text-base leading-6 text-ink placeholder:text-[#6e756f] focus:bg-white ${passwordField ? "pr-14" : ""} ${errors[key] ? "border-[#b74026] bg-[#fff5f1]" : "border-[#e2e7e3] bg-[#f0f3f8]"}`}
                  />
                  {passwordField ? <button type="button" aria-label={`${visible[key] ? "Hide" : "Show"} ${key === "confirmation" ? "confirm password" : "password"}`} aria-controls={inputId} aria-pressed={Boolean(visible[key])} onClick={() => setVisible((current) => ({ ...current, [key]: !current[key] }))} className={`absolute inset-y-0 right-0 grid min-h-12 w-12 place-items-center rounded-xl text-[#59615c] hover:bg-heritage-soft ${focusClasses}`}><Icon name={visible[key] ? "eye-off" : "eye"} className="h-5 w-5" /></button> : null}
                </div>
                {errors[key] ? <p id={`${inputId}-error`} className="text-xs leading-6 text-[#8b2718]">{errors[key]}</p> : null}
              </div>
            );
          })}
          <button type="submit" className={`flex min-h-12 w-full items-center justify-center gap-2 rounded-xl bg-heritage px-4 py-2 text-sm font-semibold leading-6 text-white hover:bg-heritage-deep disabled:opacity-60 ${focusClasses}`}><Icon name={mode === "signin" ? "arrow-right" : "user"} className="h-5 w-5 shrink-0" /><span>{mode === "signin" ? "Sign In" : "Create Account"}</span></button>
          <p className="text-center font-mono text-[10px] leading-5 text-[#59615c]">{mode === "signin" ? "Pilot preview — no login will occur." : "Pilot preview — no account will be created."}</p>
        </fieldset>
      </form>
      <div role="status" aria-label="Authentication preview result" aria-live="polite" aria-atomic="true" className={result ? "mt-4 rounded-xl border border-[#dce5df] bg-[#eaf1ed] p-4" : ""}>
        {result ? <><p className="text-xs font-bold leading-5 text-heritage">Authentication not connected</p><p className="mt-1 text-xs leading-6 text-[#4f5d54]">{resultMessage}</p><p className="mt-1 text-xs leading-6 text-[#4f5d54]">Example fields have been cleared.</p></> : null}
      </div>
      <Link href="/profile" className={`mt-4 flex min-h-12 items-center justify-center gap-2 rounded-xl px-3 text-xs font-semibold leading-6 text-heritage hover:bg-heritage-soft ${focusClasses}`}><Icon name="arrow-left" className="h-4 w-4 shrink-0" />Back to User Profile</Link>
      {!ready ? <p className="mt-2 text-xs leading-6 text-[#8b2718]">This form preview needs JavaScript. Authentication is not connected.</p> : null}
    </section></LocalizedContent>
  );
}

export function AccountAccessScreen() {
  const [mode, setMode] = useState<AccountMode>("signin");
  const [toast, setToast] = useState("");
  const signinRef = useRef<HTMLButtonElement>(null);
  const registerRef = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    if (!toast) return;
    const timer = window.setTimeout(() => setToast(""), 3000);
    return () => window.clearTimeout(timer);
  }, [toast]);

  const deferMap = () => setToast("Map will be available in a later build step.");
  const navigateModes = (event: KeyboardEvent<HTMLButtonElement>) => {
    if (!["ArrowLeft", "ArrowRight", "Home", "End"].includes(event.key)) return;
    event.preventDefault();
    const next: AccountMode = event.key === "Home" ? "signin" : event.key === "End" ? "register" : mode === "signin" ? "register" : "signin";
    setMode(next);
    (next === "signin" ? signinRef : registerRef).current?.focus();
  };

  return (
    <LocalizedContent><div data-auth-screen className="min-h-screen bg-[#edf0f5]">
      <div className="mx-auto min-h-screen w-full max-w-[1180px] bg-parchment shadow-[0_0_48px_rgba(27,67,50,0.06)]">
        <header className="sticky top-0 z-40 border-b border-[#e8ebe9] bg-white/95 backdrop-blur-md">
          <div className="flex min-h-18 items-center justify-between gap-2 px-3 py-2.5 sm:px-5 lg:px-8">
            <div className="flex min-w-0 items-center gap-1.5">
              <Link href="/profile" aria-label="Back to User Profile" className={`grid h-12 w-12 shrink-0 place-items-center rounded-xl text-[#344039] hover:bg-[#f2f4f3] ${focusClasses}`}><Icon name="arrow-left" className="h-5 w-5" /></Link>
              <Link href="/" className={`flex min-w-0 items-center gap-2 rounded-lg ${focusClasses}`}>
                <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={40} height={40} className="h-9 w-9 shrink-0 object-contain" priority />
                <span className="min-w-0 [overflow-wrap:anywhere]"><span className="block text-[13px] font-bold leading-[18px] text-heritage sm:text-[15px]">Digital Heritage Ecosystem</span><span className="block text-[10px] font-semibold leading-4 text-terracotta">Account Access</span></span>
              </Link>
            </div>
            <nav aria-label="Primary" className="hidden shrink-0 items-center gap-1 md:flex">
              {navItems.map((item) => item.href ? <Link key={item.label} href={item.href} className={`flex min-h-12 items-center rounded-lg px-2.5 text-xs font-semibold text-[#626963] hover:bg-[#f3f5f4] lg:px-3 lg:text-sm ${focusClasses}`}>{item.label}</Link> : <button key={item.label} type="button" onClick={deferMap} className={`min-h-12 rounded-lg px-2.5 text-[#626963] hover:bg-[#f3f5f4] lg:px-3 ${focusClasses}`}><span className="text-xs lg:text-sm">{item.label}</span></button>)}
            </nav>
            <Link href="/profile" aria-label="Open profile" className={`grid h-12 w-12 shrink-0 place-items-center rounded-xl bg-[#0d2f23] text-white hover:bg-heritage ${focusClasses}`}><Icon name="user" className="h-5 w-5" /></Link>
          </div>
          <div className="flex min-h-9 flex-wrap items-center justify-between gap-1 border-t border-[#f0f1f0] px-4 py-1.5 text-[10px] sm:px-6 lg:px-9"><span className="flex items-center gap-1.5 font-mono font-semibold uppercase tracking-[0.06em] text-terracotta"><Icon name="location" className="h-3.5 w-3.5" />Sylhet pilot</span><span className="font-semibold text-[#536059]">Local prototype</span></div>
        </header>
        <main className="mx-auto min-w-0 max-w-[520px] space-y-4 px-3 pb-[calc(7rem+env(safe-area-inset-bottom))] pt-3 [overflow-wrap:anywhere] sm:px-5 md:pb-10">
          <section aria-labelledby="account-access-title" className="relative overflow-hidden rounded-[22px] border-t-[3px] border-terracotta bg-heritage p-5 text-white shadow-[0_10px_28px_rgba(27,67,50,0.14)] sm:p-6">
            <div aria-hidden="true" className="pointer-events-none absolute -bottom-8 -right-6 grid h-32 w-32 place-items-center rounded-full border border-white/10"><Icon name="user" className="h-20 w-20 text-white/10" /></div>
            <div className="relative"><span className="inline-flex rounded-md bg-white/10 px-2 py-1 font-mono text-[9px] font-semibold uppercase tracking-[0.08em] text-[#c1ecd4]">Prototype preview</span><h1 id="account-access-title" className="mt-2 font-serif text-[26px] font-bold leading-tight sm:text-3xl">Account Access</h1><p lang="bn" className="font-bangla mt-1 text-lg leading-7 text-[#c1ecd4]">অ্যাকাউন্টে প্রবেশ</p><p className="mt-2 text-xs leading-6 text-[#e8f2ec] sm:text-sm">Preview the sign-in and registration experience.</p></div>
          </section>
          <aside aria-labelledby="auth-pilot-notice" className="flex items-start gap-3 rounded-[18px] border border-[#dce5df] bg-[#eaf1ed] p-4"><Icon name="book-open" className="mt-0.5 h-5 w-5 shrink-0 text-terracotta" /><div className="min-w-0"><h2 id="auth-pilot-notice" className="text-xs font-bold leading-5 text-heritage">Authentication not connected</h2><p className="mt-1 text-xs leading-6 text-[#4f5d54]">These forms are a prototype preview. They do not sign you in or create an account. Use example details only.</p></div></aside>
          <div role="tablist" aria-label="Account access mode" className="grid grid-cols-2 gap-1.5 rounded-2xl border border-[#e1e7e3] bg-[#eaf0ed] p-1.5">
            {(["signin", "register"] as const).map((item) => <button key={item} ref={item === "signin" ? signinRef : registerRef} id={`auth-${item}-tab`} type="button" role="tab" aria-selected={mode === item} aria-controls="auth-panel" tabIndex={mode === item ? 0 : -1} onClick={() => setMode(item)} onKeyDown={navigateModes} className={`flex min-h-12 min-w-0 items-center justify-center gap-2 rounded-xl px-2 py-2 text-sm font-semibold leading-6 transition-colors ${focusClasses} ${mode === item ? "bg-heritage text-white shadow-sm" : "text-[#59615c] hover:bg-white/60"}`}><Icon name={item === "signin" ? "arrow-right" : "user"} className="h-4 w-4 shrink-0" /><span>{item === "signin" ? "Sign In" : "Register"}</span></button>)}
          </div>
          {/* Remount on tab change, discarding all sample input and feedback. */}
          <AuthPreviewForm key={mode} mode={mode} />
        </main>
        <nav aria-label="Mobile primary" className="fixed inset-x-3 bottom-[max(0.5rem,env(safe-area-inset-bottom))] z-30 mx-auto flex max-w-[430px] items-stretch rounded-2xl border border-[#e2e6e3] bg-white/96 p-1.5 shadow-[0_12px_30px_rgba(22,35,28,0.14)] backdrop-blur-md md:hidden">
          {navItems.map((item) => item.href ? <Link key={item.label} href={item.href} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 font-medium text-[#626963] hover:bg-[#f3f5f4] ${focusClasses}`}><span className="grid h-7 w-7 place-items-center rounded-full"><Icon name={item.icon} className="h-[18px] w-[18px]" /></span><span className="block max-w-full text-center text-[9px] leading-4 [overflow-wrap:anywhere]">{item.label}</span></Link> : <button key={item.label} type="button" onClick={deferMap} className={`flex min-h-13 min-w-0 flex-1 flex-col items-center justify-center gap-1 rounded-xl px-0.5 text-[#626963] hover:bg-[#f3f5f4] ${focusClasses}`}><span className="grid h-7 w-7 place-items-center rounded-full"><Icon name={item.icon} className="h-[18px] w-[18px]" /></span><span className="block max-w-full text-center text-[9px] leading-4 [overflow-wrap:anywhere]">{item.label}</span></button>)}
        </nav>
      </div>
      <div role="status" aria-label="Pilot feedback" aria-live="polite" aria-atomic="true" className={`pointer-events-none fixed inset-x-4 bottom-[calc(8rem+env(safe-area-inset-bottom))] z-[60] mx-auto max-w-sm rounded-xl bg-[#17201c] px-4 py-3 text-center text-xs font-semibold leading-5 text-white shadow-xl transition-opacity md:bottom-6 ${toast ? "opacity-100" : "opacity-0"}`}>{toast}</div>
    </div></LocalizedContent>
  );
}
