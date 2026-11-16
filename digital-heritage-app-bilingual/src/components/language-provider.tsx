'use client';

import { Children, cloneElement, createContext, isValidElement, useContext, useEffect, useMemo, useRef, useState, useSyncExternalStore, type ReactElement, type ReactNode } from 'react';
import Image from 'next/image';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { translateText, type Locale } from '@/lib/i18n/translate';

type LanguageContextValue = { locale: Locale; changeLanguage: (locale: Locale) => void };
const LanguageContext = createContext<LanguageContextValue>({ locale: 'en', changeLanguage: () => {} });
export const useLanguage = () => useContext(LanguageContext);

/** Explicit boundary for user-entered strings, filenames, coordinates and source attribution. */
export function Literal({ children, fallback }: { children: ReactNode; fallback?: string }) {
  const { locale } = useLanguage();
  return <>{children || (fallback ? translateText(fallback, locale) : children)}</>;
}

const displayAttributes = ['aria-label', 'aria-description', 'alt', 'title', 'placeholder'] as const;
function localizeNode(node: ReactNode, locale: Locale): ReactNode {
  if (typeof node === 'string') return translateText(node, locale);
  if (Array.isArray(node)) return Children.map(node, (child) => localizeNode(child, locale));
  if (!isValidElement(node)) return node;
  const element = node as ReactElement<Record<string, unknown>>;
  if (element.type === Literal || element.props['data-i18n-literal']) return element;
  const changes: Record<string, unknown> = {};
  // An option without an explicit value otherwise starts returning its translated label.
  if (element.type === 'option' && element.props.value === undefined && typeof element.props.children === 'string') changes.value = element.props.children;
  for (const name of displayAttributes) if (typeof element.props[name] === 'string') changes[name] = translateText(element.props[name] as string, locale);
  if ('children' in element.props) changes.children = localizeNode(element.props.children as ReactNode, locale);
  return cloneElement(element, changes);
}

/** Declarative React render localization; no DOM text replacement or form-value mutation. */
export function LocalizedContent({ children }: { children: ReactNode }) {
  const { locale } = useLanguage();
  return <>{localizeNode(children, locale)}</>;
}

const routeNames: [RegExp, string][] = [
  [/^\/$/, 'Explore'], [/^\/places$/, 'Places Vault'], [/^\/food$/, 'Food Vault'], [/^\/culture$/, 'Culture Vault'],
  [/^\/places\/prithimpasha-zamindar-bari$/, 'Prithimpasha Zamindar Bari'], [/^\/places\/shah-jalal-dargah-complex$/, 'Shah Jalal Dargah Complex'],
  [/^\/places\/ali-amjad-clock-keane-bridge$/, "Ali Amjad's Clock & Keane Bridge"], [/^\/places\/irabati-panthashala$/, 'Irabati Panthashala'],
  [/^\/food\//, 'Gopal Mishty Ghor'], [/^\/culture\//, 'Sylheti Dhamail'], [/^\/add$/, 'Contribute Heritage'],
  [/^\/registry$/, 'Saved Heritage'], [/^\/my-submissions$/, 'My Submissions'], [/^\/submission-status$/, 'Submission Status'],
  [/^\/profile$/, 'User Profile'], [/^\/auth$/, 'Account Access'], [/^\/request-admin$/, 'Request to Become Admin'], [/^\/image-credits$/, 'Image Credits'],
  [/^\/admin$/, 'Admin Dashboard'], [/^\/admin\/review-queue$/, 'Review Queue'], [/^\/admin\/review-queue\//, 'Submission Review'],
  [/^\/admin\/heritage-records$/, 'Heritage Records'], [/^\/admin\/heritage-records\//, 'Edit Heritage Record Preview'],
  [/^\/admin\/media-library$/, 'Media Library'], [/^\/admin\/media-library\//, 'Media Detail Preview'],
  [/^\/admin\/activity-audit$/, 'Activity & Audit'], [/^\/admin\/activity-audit\//, 'Activity Detail Preview'],
  [/^\/admin\/verification$/, 'Verification Manager'], [/^\/admin\/verification\//, 'Verification Detail Preview'],
  [/^\/admin\/status$/, 'Status Manager'], [/^\/admin\/status\//, 'Publication Preview'], [/^\/admin\/tags$/, 'Tags Manager'], [/^\/admin\/tags\//, 'Tag Detail Preview'],
  [/^\/super-admin$/, 'Super Admin Dashboard'], [/^\/super-admin\/requests$/, 'Admin Access Requests'], [/^\/super-admin\/requests\//, 'Admin Request Detail'],
  [/^\/super-admin\/administrators$/, 'Administrators'], [/^\/super-admin\/administrators\//, 'Administrator Detail'],
];

const subscribeReady = () => () => {};
function LanguageChoices({ choose }: { choose: (locale: Locale) => void }) {
  const ready = useSyncExternalStore(subscribeReady, () => true, () => false);
  return <><div className="grid gap-3 sm:grid-cols-2">
    <button type="button" lang="bn" disabled={!ready} onClick={() => choose('bn')} className="min-h-16 rounded-2xl bg-heritage px-6 py-4 font-bangla text-xl font-bold text-white focus-visible:outline-offset-4">বাংলা</button>
    <button type="button" lang="en" disabled={!ready} onClick={() => choose('en')} className="min-h-16 rounded-2xl border border-[#cbd8ce] bg-white px-6 py-4 text-lg font-bold text-heritage focus-visible:outline-offset-4">English</button>
  </div>{!ready && <p className="mt-4 text-sm leading-7">Enable JavaScript to select a language. ভাষা নির্বাচন করতে জাভাস্ক্রিপ্ট চালু করুন।</p>}</>;
}

function LanguageDialog({ choose, close }: { choose: (locale: Locale) => void; close: () => void }) {
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const dialog = ref.current!;
    const opener = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    const overflow = document.body.style.overflow;
    dialog.showModal(); document.body.style.overflow = 'hidden';
    dialog.querySelector<HTMLButtonElement>('button')?.focus();
    return () => { dialog.close(); document.body.style.overflow = overflow; opener?.focus({ preventScroll: true }); };
  }, []);
  return <dialog ref={ref} aria-labelledby="change-language-title" onCancel={(event) => { event.preventDefault(); close(); }} onClick={(event) => { if (event.target === event.currentTarget) { const rect = event.currentTarget.getBoundingClientRect(); if (event.clientX < rect.left || event.clientX > rect.right || event.clientY < rect.top || event.clientY > rect.bottom) { event.preventDefault(); close(); } } }} onKeyDown={(event) => {
    if (event.key !== 'Tab') return;
    const buttons = [...ref.current!.querySelectorAll('button')];
    if (event.shiftKey && document.activeElement === buttons[0]) { event.preventDefault(); buttons.at(-1)?.focus(); }
    else if (!event.shiftKey && document.activeElement === buttons.at(-1)) { event.preventDefault(); buttons[0]?.focus(); }
  }} className="fixed inset-0 m-auto max-h-[90dvh] w-[calc(100%-2rem)] max-w-lg overflow-y-auto rounded-3xl border-0 bg-parchment p-6 text-heritage shadow-2xl backdrop:bg-black/40">
    <h2 id="change-language-title" className="mb-5 text-xl font-bold leading-relaxed">Choose your language / <span lang="bn" className="font-bangla">আপনার ভাষা নির্বাচন করুন</span></h2>
    <LanguageChoices choose={choose} />
    <button type="button" onClick={close} className="mt-4 min-h-12 w-full rounded-xl border border-[#cbd8ce] px-4 text-sm font-semibold">Close / <span lang="bn" className="font-bangla">বন্ধ করুন</span></button>
  </dialog>;
}

export function LanguageProvider({ children }: { children: ReactNode }) {
  const [selected, setSelected] = useState<Locale | null>(null);
  const [dialogOpen, setDialogOpen] = useState(false);
  const pathname = usePathname();
  const originalTitle = useRef('');
  const writtenTitle = useRef('');
  const locale = selected ?? 'en';
  const context = useMemo(() => ({ locale, changeLanguage: setSelected }), [locale]);
  useEffect(() => {
    document.documentElement.lang = locale;
    if (!selected) return;
    const update = () => {
      if (document.title !== writtenTitle.current) originalTitle.current = document.title;
      if (!originalTitle.current) originalTitle.current = routeNames.find(([pattern]) => pattern.test(pathname))?.[1] ?? 'Digital Heritage Ecosystem';
      const title = translateText(originalTitle.current, locale);
      writtenTitle.current = title;
      if (document.title !== title) document.title = title;
    };
    update();
    const titleElement = document.querySelector('title');
    const observer = new MutationObserver(update);
    if (titleElement) observer.observe(titleElement, { childList: true, characterData: true, subtree: true });
    return () => observer.disconnect();
  }, [locale, selected, pathname]);
  return <LanguageContext.Provider value={context}>
    {selected === null ? <main data-language-selector className="grid min-h-dvh place-items-center bg-parchment px-5 py-10 text-heritage">
      <section aria-labelledby="language-heading" className="w-full max-w-xl rounded-[28px] border border-[#dce5df] bg-white p-6 shadow-[0_10px_40px_rgba(27,67,50,0.08)] sm:p-10">
        <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem / ডিজিটাল হেরিটেজ ইকোসিস্টেমের প্রতীক" width={80} height={80} priority className="mx-auto mb-4 object-contain" />
        <p className="text-center text-sm font-bold">Digital Heritage Ecosystem</p>
        <p lang="bn" className="mt-1 text-center font-bangla text-sm text-terracotta">বাংলাদেশের ঐতিহ্য</p>
        <h1 id="language-heading" className="my-6 text-center text-2xl font-bold leading-relaxed">Choose your language<br /><span lang="bn" className="font-bangla">আপনার ভাষা নির্বাচন করুন</span></h1>
        <LanguageChoices choose={setSelected} />
      </section>
    </main> : <>
      {children}
      <footer className="border-t border-[#dfe5e1] bg-[#17261f] px-4 py-5 text-center text-white">
        <Link href="/image-credits" className="inline-flex min-h-11 items-center rounded-xl px-4 text-xs font-semibold underline decoration-[#8fb39f] underline-offset-4 hover:bg-white/10 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white">{translateText('Image credits & media rights', locale)}</Link>
        <button type="button" aria-label={`Language / ভাষা: ${locale === 'bn' ? 'বাংলা' : 'English'}`} aria-haspopup="dialog" onClick={() => setDialogOpen(true)} className="mx-auto mt-2 flex min-h-12 max-w-full flex-wrap items-center justify-center rounded-xl border border-white/30 px-5 py-2 text-sm font-semibold hover:bg-white/10 focus-visible:outline-offset-4">Language / <span lang="bn" className="ml-1 font-bangla">ভাষা</span>: {locale === 'bn' ? 'বাংলা' : 'English'}</button>
      </footer>
      {dialogOpen && <LanguageDialog close={() => setDialogOpen(false)} choose={(language) => { setSelected(language); setDialogOpen(false); }} />}
    </>}
  </LanguageContext.Provider>;
}
