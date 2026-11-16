import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { SuperAdminDetailScreen } from "@/components/super-admin-detail-screen";
import { administratorExamples, findAdministratorExample } from "@/lib/super-admin-preview";
export const metadata: Metadata = { title: "Administrator Detail & Permissions" };
export function generateStaticParams() { return administratorExamples.map((entry) => ({ exampleId: entry.id })); }
export default async function Page({ params }: { params: Promise<{ exampleId: string }> }) { const { exampleId } = await params; const entry = findAdministratorExample(exampleId); if (!entry) notFound(); return <LocalizedContent><SuperAdminDetailScreen key={entry.id} kind="administrator" entry={entry} /></LocalizedContent>; }
