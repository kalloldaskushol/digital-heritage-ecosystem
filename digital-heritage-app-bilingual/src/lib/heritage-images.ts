import imageManifest from "@/lib/heritage-images.json";

export type ImageRightsStatus = "cleared" | "prototype-only";

export type HeritageImage = {
  src: string;
  alt: string;
  creator: string;
  sourceUrl: string | null;
  licenseName: string;
  licenseUrl: string | null;
  rightsStatus: ImageRightsStatus;
  modifications: string;
};

export type HeritageImageKey = keyof typeof imageManifest;

export const heritageImages = imageManifest as Record<
  HeritageImageKey,
  HeritageImage
>;

export const heritageImageEntries = Object.entries(heritageImages) as [
  HeritageImageKey,
  HeritageImage,
][];
