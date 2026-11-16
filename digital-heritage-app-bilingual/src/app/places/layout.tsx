import type { Metadata } from "next";
import type { ReactNode } from "react";

export const metadata: Metadata = {
  title: "Places Vault",
};

export default function PlacesLayout({ children }: { children: ReactNode }) {
  return children;
}
