import type { Metadata } from "next";
import type { ReactNode } from "react";

export const metadata: Metadata = {
  title: "Contribute Heritage",
};

export default function AddLayout({ children }: { children: ReactNode }) {
  return children;
}
