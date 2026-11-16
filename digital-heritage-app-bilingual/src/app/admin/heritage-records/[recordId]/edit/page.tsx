import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { EditHeritageRecordScreen } from "@/components/edit-heritage-record-screen";
import { adminHeritageRecords, findAdminRecord } from "@/lib/admin-heritage-records";
export const metadata: Metadata = { title: "Edit Heritage Record Preview", description: "Compare proposed changes locally. No record is updated or published." };
export function generateStaticParams() { return adminHeritageRecords.map((record) => ({ recordId: record.id })); }
export default async function EditHeritageRecordPage({ params }: { params: Promise<{ recordId: string }> }) {
  const record = findAdminRecord((await params).recordId);
  if (!record) notFound();
  return <LocalizedContent><EditHeritageRecordScreen key={record.id} record={record} /></LocalizedContent>;
}
