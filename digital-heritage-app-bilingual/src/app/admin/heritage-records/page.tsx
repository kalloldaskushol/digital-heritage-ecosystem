import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { HeritageRecordsScreen } from "@/components/heritage-records-screen";
export const metadata: Metadata = { title: "Heritage Records", description: "Browse existing non-authoritative pilot records and open a local editing preview." };
export default function HeritageRecordsPage() { return <LocalizedContent><HeritageRecordsScreen /></LocalizedContent>; }
