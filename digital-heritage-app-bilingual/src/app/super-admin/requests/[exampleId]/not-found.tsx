import { LocalizedContent } from '@/components/language-provider';
import { AccessFallback } from "@/components/super-admin-ui";
export default function NotFound() { return <LocalizedContent><AccessFallback administrator={false} /></LocalizedContent>; }
