import { readFile, writeFile, mkdir } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import sharp from 'sharp';
import subsetFont from 'subset-font';

const root = fileURLToPath(new URL('../', import.meta.url));
const read = (name) => readFile(path.join(root, name));

// 원본 글꼴은 보존하고 현재 페이지에서 사용하는 문자만 별도 파일로 만듭니다.
const sources = [
  'pages/index.vue', 'components/AppButton/AppButton.vue',
  'components/PhoneMockup/PhoneMockup.vue', 'config/screenshots.ts', 'nuxt.config.ts',
];
const contents = await Promise.all(sources.map(read));
const characters = `0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz${contents.join('')}`;
for (const weight of ['Regular', 'SemiBold']) {
  const font = await read(`assets/fonts/Pretendard-${weight}.subset.woff2`);
  const subset = await subsetFont(font, characters, { targetFormat: 'woff2' });
  await writeFile(path.join(root, `assets/fonts/Pretendard-${weight}.landing.woff2`), subset);
  console.log(`${weight}: ${font.length} -> ${subset.length} bytes`);
}

await mkdir(path.join(root, 'public/mockups'), { recursive: true });
for (const width of [480, 960]) {
  await sharp(await read('assets/mockups/iphone-16-pro-black.png'))
    .resize({ width })
    .webp({ quality: 85 })
    .toFile(path.join(root, `public/mockups/iphone-16-pro-${width}.webp`));
}
