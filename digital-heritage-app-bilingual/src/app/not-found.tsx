import Image from 'next/image';
import Link from 'next/link';
import { LocalizedContent } from '@/components/language-provider';

export default function NotFound() {
  return <LocalizedContent><main className="mx-auto grid min-h-[70dvh] max-w-xl place-content-center gap-5 px-5 py-12 text-center text-heritage">
    <Image src="/images/heritage-logo.png" alt="Digital Heritage Ecosystem emblem" width={72} height={72} className="mx-auto" />
    <p className="font-mono text-sm">404</p>
    <h1 className="font-serif text-3xl font-bold">Page not found</h1>
    <p className="text-sm leading-7">This address is not part of the current prototype. You can return to Explore without changing your saved drafts.</p>
    <Link href="/" className="mx-auto inline-flex min-h-12 items-center rounded-xl bg-heritage px-5 py-3 text-sm font-semibold text-white focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-terracotta">Back to Explore</Link>
  </main></LocalizedContent>;
}
