import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

// Reuse the brand generator's pinned dependencies and approved SVG masters.
const root = fileURLToPath(new URL('../', import.meta.url));
const require = createRequire(new URL('../website/package.json', import.meta.url));
const { Resvg } = require('@resvg/resvg-js');
const { PNG } = require('pngjs');
const folder = path.join(root, 'docs/store/assets');
const icon = fs.readFileSync(path.join(root, 'assets/brand/app-icon.svg'), 'utf8');
const wordmark = fs.readFileSync(path.join(root, 'assets/brand/wordmark.svg'), 'utf8');
const square = icon.replace('rx="112"', 'rx="0"');
if (square === icon) throw new Error('App icon tile not found');
fs.mkdirSync(folder, { recursive: true });

function writePng(name, svg, width, height) {
  const result = new Resvg(svg, {
    fitTo: { mode: 'width', value: width },
    font: {
      fontFiles: [path.join(root, 'apps/pack_ping/assets/fonts/PretendardVariable.ttf')],
      loadSystemFonts: false,
      defaultFontFamily: 'Pretendard',
    },
  }).render();
  if (result.width !== width || result.height !== height) throw new Error(`${name}: invalid dimensions`);
  const pixels = Buffer.from(result.pixels);
  for (let i = 3; i < pixels.length; i += 4) {
    if (pixels[i] !== 255) throw new Error(`${name}: transparent pixels found`);
  }
  fs.writeFileSync(path.join(folder, name), PNG.sync.write({ width, height, data: pixels }, {
    colorType: 2, inputColorType: 6, inputHasAlpha: true,
  }));
}

function place(svg, x, y, width, height) {
  return svg.replace(/<svg\b[^>]*>/, (tag) => tag
    .replace(/\swidth="[^"]*"/, ` width="${width}"`)
    .replace(/\sheight="[^"]*"/, ` height="${height}"`)
    .replace('<svg ', `<svg x="${x}" y="${y}" `));
}

writePng('app-store-icon-1024.png', square, 1024, 1024);
writePng('google-play-icon-512.png', square, 512, 512);
const graphic = `<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="500" viewBox="0 0 1024 500">
  <rect width="1024" height="500" fill="#F8F5FF"/>
  <circle cx="1010" cy="40" r="230" fill="#E9DEFF"/>
  <circle cx="1000" cy="500" r="190" fill="#E0F4FF"/>
  ${place(wordmark, 72, 158, 540, 142)}
  <text x="82" y="345" fill="#494052" font-size="29" font-family="Pretendard">장소마다 챙기는 물건과 할 일</text>
  ${place(icon, 674, 120, 260, 260)}
</svg>\n`;
fs.writeFileSync(path.join(folder, 'google-play-feature.svg'), graphic);
writePng('google-play-feature-1024x500.png', graphic, 1024, 500);
console.log('Store icons and feature graphic generated in docs/store/assets/ (opaque RGB PNG).');
