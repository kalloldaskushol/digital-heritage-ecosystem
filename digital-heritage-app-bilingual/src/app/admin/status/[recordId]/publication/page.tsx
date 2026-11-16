import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { PublicationPreviewScreen } from "@/components/publication-preview-screen";
import { adminHeritageRecords, findAdminRecord } from "@/lib/admin-heritage-records";

export const metadata: Metadata = { title: "Publication Preview" };
export function generateStaticParams() { return adminHeritageRecords.map((record) => ({ recordId: record.id })); }
export default async function Page({ params }: { params: Promise<{ recordId: string }> }) {
  const { recordId } = await params;
  const record = findAdminRecord(recordId);
  if (!record) notFound();
  return <LocalizedContent><PublicationPreviewScreen key={record.id} record={record} /></LocalizedContent>;
}
