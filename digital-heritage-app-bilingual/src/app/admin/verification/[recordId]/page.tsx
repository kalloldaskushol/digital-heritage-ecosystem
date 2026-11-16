import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { VerificationDetailScreen } from "@/components/verification-detail-screen";
import { findAdminRecord } from "@/lib/admin-heritage-records";
import { verificationRecords } from "@/lib/verification-preview";
export const metadata: Metadata = { title: "Verification Detail Preview", description: "Local-only review outcomes; no official verification, publication or saved decisions." };
export function generateStaticParams() { return verificationRecords.map((record) => ({ recordId: record.id })); }
export default async function VerificationDetailPage({ params }: { params: Promise<{ recordId: string }> }) {
  const record = findAdminRecord((await params).recordId);
  if (!record) notFound();
  return <LocalizedContent><VerificationDetailScreen key={record.id} record={record} /></LocalizedContent>;
}
