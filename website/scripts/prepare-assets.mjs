import { readFile, writeFile, mkdir } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import sharp from 'sharp';
import subsetFont from 'subset-font';
import { Resvg } from '@resvg/resvg-js';

const root = fileURLToPath(new URL('../', import.meta.url));
const read = (name) => readFile(path.join(root, name));
await import('../../scripts/generate_mascot_assets.mjs');

// 원본 글꼴은 보존하고 현재 페이지에서 사용하는 문자만 별도 파일로 만듭니다.
const sources = [
  'pages/index.vue', 'components/AppButton/AppButton.vue',
  'components/PhoneMockup/PhoneMockup.vue', 'components/Chaenggimi/Chaenggimi.vue', 'config/screenshots.ts', 'config/site.ts', 'nuxt.config.ts',
];
const contents = await Promise.all(sources.map(read));
const characters = `0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz${contents.join('')}`;
for (const weight of ['Regular', 'SemiBold']) {
  const font = await read(`assets/fonts/Pretendard-${weight}.subset.woff2`);
  const subset = await subsetFont(font, characters, { targetFormat: 'woff2' });
  await writeFile(path.join(root, `assets/fonts/Pretendard-${weight}.landing.woff2`), subset);
  console.log(`${weight}: ${font.length} -> ${subset.length} bytes`);
}

const wordmark = (await read('public/brand/wordmark.svg')).toString('base64');
const mascot = (await read('public/brand/chaenggimi.svg')).toString('base64');
const social = `<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630">
  <rect width="1200" height="630" fill="#F8F5EE"/>
  <circle cx="1020" cy="520" r="330" fill="#E8DBFF"/>
  <image href="data:image/svg+xml;base64,${wordmark}" x="104" y="242" width="560" height="147"/>
  <image href="data:image/svg+xml;base64,${mascot}" x="736" y="92" width="420" height="405"/>
</svg>`;
await writeFile(path.join(root, 'public/brand/social.png'), new Resvg(social).render().asPng());

await mkdir(path.join(root, 'public/mockups'), { recursive: true });
for (const width of [480, 960]) {
  await sharp(await read('assets/mockups/iphone-16-pro-black.png'))
    .resize({ width })
    .webp({ quality: 85 })
    .toFile(path.join(root, `public/mockups/iphone-16-pro-${width}.webp`));
}
