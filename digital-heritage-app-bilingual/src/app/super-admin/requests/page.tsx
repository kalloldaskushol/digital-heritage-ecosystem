import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { AccessDirectoryScreen } from "@/components/super-admin-directory-screens";
export const metadata: Metadata = { title: "Admin Access Requests" };
export default function Page() { return <LocalizedContent><AccessDirectoryScreen /></LocalizedContent>; }
