import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { MediaDetailScreen } from "@/components/media-detail-screen";
import { adminMediaRecords, findAdminMedia } from "@/lib/admin-media-library";
export const metadata: Metadata = { title: "Media Detail Preview", description: "Existing photograph, descriptive alt text and actual pilot usage destinations. Media editing is deferred." };
export function generateStaticParams() { return adminMediaRecords.map((record) => ({ imageKey: record.key })); }
export default async function MediaDetailPage({ params }: { params: Promise<{ imageKey: string }> }) {
  const record = findAdminMedia((await params).imageKey);
  if (!record) notFound();
  return <LocalizedContent><MediaDetailScreen record={record} /></LocalizedContent>;
}
