import sharp from 'sharp';
import { dirname } from 'path';
import { fileURLToPath } from 'url';
import fs from 'fs';

const __dirname = dirname(fileURLToPath(import.meta.url));
const projectRoot = dirname(__dirname);
const srcPng = `${projectRoot}/assets/icons/edulink_app_icon.png`;
const webDir = `${projectRoot}/web`;
const iconsDir = `${webDir}/icons`;

const ensureDir = (p) => { if (!fs.existsSync(p)) fs.mkdirSync(p, { recursive: true }); };

ensureDir(iconsDir);

const tasks = [
  { out: `${webDir}/favicon.png`, size: 32 },
  { out: `${iconsDir}/Icon-192.png`, size: 192 },
  { out: `${iconsDir}/Icon-512.png`, size: 512 },
  { out: `${iconsDir}/Icon-maskable-192.png`, size: 192 },
  { out: `${iconsDir}/Icon-maskable-512.png`, size: 512 },
  { out: `${iconsDir}/apple-touch-icon-180.png`, size: 180 }
];

(async () => {
  try {
    if (!fs.existsSync(srcPng)) throw new Error(`Source PNG missing: ${srcPng}`);
    for (const t of tasks) {
      await sharp(srcPng)
        .resize(t.size, t.size, { fit: 'cover' })
        .png({ compressionLevel: 9 })
        .toFile(t.out);
      console.log(`Generated ${t.out}`);
    }
    console.log('Web icons generated successfully.');
  } catch (e) {
    console.error('Failed generating web icons:', e.message);
    process.exit(1);
  }
})();
