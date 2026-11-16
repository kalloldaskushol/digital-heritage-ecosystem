import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { StatusManagerScreen } from "@/components/status-manager-screen";

export const metadata: Metadata = { title: "Status Manager" };
export default function Page() { return <LocalizedContent><StatusManagerScreen /></LocalizedContent>; }
