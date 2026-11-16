import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { MediaLibraryScreen } from "@/components/media-library-screen";
export const metadata: Metadata = { title: "Media Library", description: "Read-only browsing of the nine existing local pilot photographs." };
export default function MediaLibraryPage() { return <LocalizedContent><MediaLibraryScreen /></LocalizedContent>; }
