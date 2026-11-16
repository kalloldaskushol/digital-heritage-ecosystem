import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { UserProfileScreen } from "@/components/user-profile-screen";

export const metadata: Metadata = {
  title: "User Profile",
  description:
    "Access saved heritage, local drafts, and the pilot submission-status screen. Accounts and sign-in are not connected.",
};

export default function UserProfilePage() {
  return <LocalizedContent><UserProfileScreen /></LocalizedContent>;
}
