import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { TagsManagerScreen } from "@/components/tags-manager-screen";

export const metadata: Metadata = { title: "Tags Manager" };
export default function Page() { return <LocalizedContent><TagsManagerScreen /></LocalizedContent>; }
