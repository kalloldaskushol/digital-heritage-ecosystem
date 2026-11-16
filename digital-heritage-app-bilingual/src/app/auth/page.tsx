import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { AccountAccessScreen } from "@/components/account-access-screen";

export const metadata: Metadata = {
  title: "Account Access",
  description:
    "Preview Sign In and Register forms. Authentication is not connected; no login or account creation occurs.",
};

export default function AccountAccessPage() {
  return <LocalizedContent><AccountAccessScreen /></LocalizedContent>;
}
