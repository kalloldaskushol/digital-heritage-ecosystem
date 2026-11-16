import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { MonumentDetailScreen } from "@/components/monument-detail-screen";
import { irabatiPanthashalaRecord } from "@/lib/heritage-data";

export const metadata: Metadata = {
  title: "Irabati Panthashala | Places Vault",
  description:
    "Explore the source-reviewed prototype dossier for Irabati Panthashala near Sarighat, Jaintiapur, Sylhet.",
};

export default function IrabatiPanthashalaPage() {
  return <LocalizedContent><MonumentDetailScreen record={irabatiPanthashalaRecord} /></LocalizedContent>;
}
