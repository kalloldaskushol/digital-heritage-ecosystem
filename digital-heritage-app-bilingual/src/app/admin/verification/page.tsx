import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { VerificationManagerScreen } from "@/components/verification-manager-screen";
export const metadata: Metadata = { title: "Verification Manager", description: "Browse local pilot records without changing verification or publication status." };
export default function VerificationPage() { return <LocalizedContent><VerificationManagerScreen /></LocalizedContent>; }
