import type { Metadata } from "next";
import type { ReactNode } from "react";

export const metadata: Metadata = {
  title: "Culture Vault",
};

export default function CultureLayout({ children }: { children: ReactNode }) {
  return children;
}
