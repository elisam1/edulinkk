import sharp from 'sharp';
import { dirname } from 'path';
import { fileURLToPath } from 'url';
import fs from 'fs';

const __dirname = dirname(fileURLToPath(import.meta.url));
const projectRoot = dirname(__dirname);
const inputSvg = `${projectRoot}/assets/icons/edulink_app_icon.svg`;
const outputPng = `${projectRoot}/assets/icons/edulink_app_icon.png`;

(async () => {
  try {
    if (!fs.existsSync(inputSvg)) {
      throw new Error(`SVG not found at ${inputSvg}`);
    }
    await sharp(inputSvg)
      .resize(1024, 1024, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
      .png({ compressionLevel: 9 })
      .toFile(outputPng);
    console.log(`Exported PNG: ${outputPng}`);
  } catch (err) {
    console.error('Failed to export icon PNG:', err.message);
    process.exit(1);
  }
})();
