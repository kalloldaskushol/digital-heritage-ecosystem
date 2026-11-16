import { existsSync, readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const projectRoot = join(dirname(fileURLToPath(import.meta.url)), "..");
const manifestPath = join(projectRoot, "src", "lib", "heritage-images.json");
const manifest = JSON.parse(readFileSync(manifestPath, "utf8"));
const releaseMode = process.argv.includes("--release");
const requiredFields = [
  "src",
  "alt",
  "creator",
  "licenseName",
  "rightsStatus",
  "modifications",
];

const errors = [];
const documentedFiles = new Set();
const prototypeOnly = [];

for (const [id, image] of Object.entries(manifest)) {
  for (const field of requiredFields) {
    if (typeof image[field] !== "string" || image[field].trim() === "") {
      errors.push(`${id}: missing ${field}`);
    }
  }

  if (!image.src?.startsWith("/images/")) {
    errors.push(`${id}: src must be a local /images/ path`);
    continue;
  }

  if (!["cleared", "prototype-only"].includes(image.rightsStatus)) {
    errors.push(`${id}: invalid rightsStatus ${image.rightsStatus}`);
  }

  if (image.sourceUrl !== null && (typeof image.sourceUrl !== "string" || image.sourceUrl.trim() === "")) {
    errors.push(`${id}: sourceUrl must be a non-empty string or null`);
  }

  if (image.rightsStatus === "cleared" && !image.licenseUrl) {
    errors.push(`${id}: cleared media must include a licenseUrl`);
  }

  if (image.rightsStatus === "prototype-only") {
    prototypeOnly.push(id);
  }

  const localPathname = new URL(image.src, "https://local.invalid").pathname;
  const filename = decodeURIComponent(localPathname).replace("/images/", "");
  documentedFiles.add(filename);
  if (!existsSync(join(projectRoot, "public", "images", filename))) {
    errors.push(`${id}: local file ${image.src} does not exist`);
  }
}

const imageDirectory = join(projectRoot, "public", "images");
const undocumented = readdirSync(imageDirectory).filter(
  (filename) =>
    /\.(avif|jpe?g|png|webp)$/i.test(filename) &&
    filename !== "heritage-logo.png" &&
    !documentedFiles.has(filename),
);

if (undocumented.length > 0) {
  errors.push(`undocumented local images: ${undocumented.join(", ")}`);
}

if (releaseMode && prototypeOnly.length > 0) {
  errors.push(
    `release blocked by prototype-only media: ${prototypeOnly.join(", ")}`,
  );
}

if (errors.length > 0) {
  console.error("Image rights check failed:");
  for (const error of errors) console.error(`- ${error}`);
  process.exit(1);
}

console.log(
  `Image rights check passed for ${Object.keys(manifest).length} images (${prototypeOnly.length} prototype-only).`,
);
