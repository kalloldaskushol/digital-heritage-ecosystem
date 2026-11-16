import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { SuperAdminDetailScreen } from "@/components/super-admin-detail-screen";
import { accessRequestExamples, findRequestExample } from "@/lib/super-admin-preview";
export const metadata: Metadata = { title: "Admin Request Detail" };
export function generateStaticParams() { return accessRequestExamples.map((entry) => ({ exampleId: entry.id })); }
export default async function Page({ params }: { params: Promise<{ exampleId: string }> }) { const { exampleId } = await params; const entry = findRequestExample(exampleId); if (!entry) notFound(); return <LocalizedContent><SuperAdminDetailScreen key={entry.id} kind="request" entry={entry} /></LocalizedContent>; }
