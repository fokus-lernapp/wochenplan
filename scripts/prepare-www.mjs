/**
 * Bereitet die Web-App für Capacitor vor.
 * Kopiert die fertige index.html nach www/index.html.
 *
 * Aufruf: npm run build:web
 */
import { copyFile, mkdir, stat } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import path from "node:path";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const source = path.join(root, "index.html");
const targetDir = path.join(root, "www");
const target = path.join(targetDir, "index.html");

try {
  await stat(source);
} catch {
  console.error("index.html wurde nicht gefunden. Bitte im Projektordner ausführen.");
  process.exit(1);
}

await mkdir(targetDir, { recursive: true });
await copyFile(source, target);

const { size } = await stat(target);
console.log(`www/index.html wurde erstellt (${(size / 1024).toFixed(1)} KB).`);
