import { LocalizedContent } from '@/components/language-provider';
import { MonumentDetailScreen } from "@/components/monument-detail-screen";
import { aliAmjadKeaneBridgeRecord } from "@/lib/heritage-data";

export default function AliAmjadClockKeaneBridgePage() {
  return <LocalizedContent><MonumentDetailScreen record={aliAmjadKeaneBridgeRecord} /></LocalizedContent>;
}
