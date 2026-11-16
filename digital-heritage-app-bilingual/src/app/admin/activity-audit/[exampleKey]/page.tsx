import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { ActivityDetailScreen } from "@/components/activity-detail-screen";
import { activityExamples, findActivityExample } from "@/lib/activity-audit-preview";
export const metadata: Metadata = { title: "Activity Detail Preview", description: "An illustrative event, not a saved edit or a live audit entry." };
export function generateStaticParams() { return activityExamples.map((example) => ({ exampleKey: example.key })); }
export default async function ActivityDetailPage({ params }: { params: Promise<{ exampleKey: string }> }) {
  const example = findActivityExample((await params).exampleKey);
  if (!example) notFound();
  return <LocalizedContent><ActivityDetailScreen example={example} /></LocalizedContent>;
}
