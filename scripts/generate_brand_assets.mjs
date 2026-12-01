import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

// Run `npm ci` in website first. The two SVG files are the editable masters.
const root = fileURLToPath(new URL('../', import.meta.url));
const require = createRequire(new URL('../website/package.json', import.meta.url));
const { Resvg } = require('@resvg/resvg-js');
const { PNG } = require('pngjs');
const read = (name) => fs.readFileSync(path.join(root, name), 'utf8');
function write(name, contents) {
  const target = path.join(root, name);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, contents);
}
function render(svg, size) {
  return new Resvg(svg, { fitTo: { mode: 'width', value: size } }).render();
}
function png(name, svg, size, opaque = false) {
  const result = render(svg, size);
  if (opaque) {
    const pixels = Buffer.from(result.pixels);
    for (let i = 3; i < pixels.length; i += 4) {
      if (pixels[i] !== 255) throw new Error(`${name}: icon must be opaque`);
    }
    write(name, PNG.sync.write({ width: result.width, height: result.height, data: pixels }, {
      colorType: 2, inputColorType: 6, inputHasAlpha: true,
    }));
  } else {
    write(name, result.asPng());
  }
}

const wordmark = read('assets/brand/wordmark.svg');
const icon = read('assets/brand/app-icon.svg');
const square = icon.replace('rx="112"', 'rx="0"');
if (square === icon) throw new Error('App icon tile not found');

// The OS supplies the launcher mask. Adaptive foreground stays in its safe circle.
let foreground = icon.replace(/  <g id="app-tile">[\s\S]*?<\/g>\n/, '');
foreground = foreground.replace('<g id="mascot"', '<g transform="translate(256 256) scale(0.70) translate(-256 -256)"><g id="mascot"')
  .replace('</svg>', '</g></svg>');
const pixels = render(foreground, 512).pixels;
const safeRadius = (512 * 66) / 108 / 2;
let maxRadius = 0;
for (let y = 0; y < 512; y++) {
  for (let x = 0; x < 512; x++) {
    if (pixels[(y * 512 + x) * 4 + 3] > 0) {
      maxRadius = Math.max(maxRadius, Math.hypot(x + 0.5 - 256, y + 0.5 - 256));
    }
  }
}
if (maxRadius > safeRadius) throw new Error(`Adaptive foreground exceeds safe circle: ${maxRadius}`);

png('apps/pack_ping/assets/brand/wordmark.png', wordmark, 1600);
write('website/public/brand/wordmark.svg', wordmark);
write('website/public/brand/app-icon.svg', icon);
png('website/public/favicon.png', icon, 32);
png('website/public/apple-touch-icon.png', square, 180, true);
png('apps/pack_ping/web/favicon.png', icon, 32);
png('apps/pack_ping/web/apple-touch-icon.png', square, 180, true);
for (const size of [192, 512]) {
  png(`apps/pack_ping/web/icons/Icon-${size}.png`, icon, size);
  png(`apps/pack_ping/web/icons/Icon-maskable-${size}.png`, square, size, true);
}

const catalog = 'apps/pack_ping/ios/Runner/Assets.xcassets/AppIcon.appiconset/';
const images = JSON.parse(read(`${catalog}Contents.json`)).images;
const written = new Set();
for (const image of images) {
  if (!image.filename || written.has(image.filename)) continue;
  const size = Math.round(Number(image.size.split('x')[0]) * Number(image.scale.replace('x', '')));
  png(catalog + image.filename, square, size, true);
  written.add(image.filename);
}

for (const [density, scale] of Object.entries({ mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 })) {
  const folder = `apps/pack_ping/android/app/src/main/res/mipmap-${density}/`;
  png(folder + 'ic_launcher.png', icon, Math.round(48 * scale));
  png(folder + 'ic_launcher_foreground.png', foreground, Math.round(108 * scale));
}
write('apps/pack_ping/android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml', `<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>\n`);
write('apps/pack_ping/android/app/src/main/res/drawable/ic_launcher_background.xml', `<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <gradient android:angle="315" android:startColor="#69C9FF" android:centerColor="#28B1FF" android:endColor="#0796FA" />
</shape>\n`);
console.log(`Brand assets generated. Adaptive foreground radius: ${maxRadius.toFixed(1)} / ${safeRadius.toFixed(1)}px.`);
