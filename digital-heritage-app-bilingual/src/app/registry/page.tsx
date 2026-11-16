import { LocalizedContent } from '@/components/language-provider';
import type { Metadata } from "next";
import { RegistryScreen } from "@/components/registry-screen";

export const metadata: Metadata = {
  title: "Saved Heritage",
  description: "Revisit heritage places, food candidates, and living traditions saved locally on this device.",
};

export default function RegistryPage() {
  return <LocalizedContent><RegistryScreen /></LocalizedContent>;
}
