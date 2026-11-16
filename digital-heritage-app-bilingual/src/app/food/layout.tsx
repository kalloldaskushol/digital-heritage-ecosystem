import type { Metadata } from "next";
import type { ReactNode } from "react";

export const metadata: Metadata = {
  title: "Food Heritage Vault",
};

export default function FoodLayout({ children }: { children: ReactNode }) {
  return children;
}
