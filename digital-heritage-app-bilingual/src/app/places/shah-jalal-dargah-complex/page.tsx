import { LocalizedContent } from '@/components/language-provider';
import { MonumentDetailScreen } from "@/components/monument-detail-screen";
import { shahJalalMonumentRecord } from "@/lib/heritage-data";

export default function ShahJalalDargahComplexPage() {
  return <LocalizedContent><MonumentDetailScreen record={shahJalalMonumentRecord} /></LocalizedContent>;
}
