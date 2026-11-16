import type { Metadata } from "next";
import { ImageCreditsScreen } from "@/components/image-credits-screen";
export const metadata: Metadata = {
  title: "Image Credits",
  description: "Sources, licenses, and prototype rights status for project photography.",
};
export default function ImageCreditsPage() { return <ImageCreditsScreen />; }
