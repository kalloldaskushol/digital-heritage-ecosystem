import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { TagDetailScreen } from "@/components/tag-detail-screen";
import { findTagExample, tagExamples } from "@/lib/tag-preview";

export const metadata: Metadata = { title: "Tag Detail Preview" };
export function generateStaticParams() { return tagExamples.map((tag) => ({ tagId: tag.id })); }
export default async function Page({ params }: { params: Promise<{ tagId: string }> }) {
  const { tagId } = await params;
  const tag = findTagExample(tagId);
  if (!tag) notFound();
  return <LocalizedContent><TagDetailScreen key={tag.id} tag={tag} /></LocalizedContent>;
}
