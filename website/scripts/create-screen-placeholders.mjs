import { readFile, writeFile, mkdir, access, mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { Resvg } from '@resvg/resvg-js';
import subsetFont from 'subset-font';

// 최초 영역 생성용입니다. 일반 빌드는 실제 캡처를 덮어쓰지 않습니다.
const root = fileURLToPath(new URL('../', import.meta.url));
const mascot = (await readFile(path.join(root, 'public/brand/chaenggimi.svg'))).toString('base64');
const font = await subsetFont(
  await readFile(path.join(root, 'assets/fonts/Pretendard-SemiBold.subset.woff2')),
  '준비물 목록장소 등록완료 체크앱 화면 캡처 영역실제 화면은 곧 만나요',
  { targetFormat: 'sfnt' },
);
const fontDirectory = await mkdtemp(path.join(tmpdir(), 'packping-font-'));
const fontFile = path.join(fontDirectory, 'Pretendard.ttf');
await writeFile(fontFile, font);
await mkdir(path.join(root, 'public/screens'), { recursive: true });
for (const [name, title] of [['home', '준비물 목록'], ['place', '장소 등록'], ['checklist', '완료 체크']]) {
  const target = path.join(root, `public/screens/${name}.png`);
  try { await access(target); continue; } catch { /* 기존 캡처는 보존합니다. */ }
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="1206" height="2622" viewBox="0 0 1206 2622">
    <rect width="1206" height="2622" fill="#F7F4FF"/>
    <circle cx="603" cy="1170" r="400" fill="#E8DBFF"/>
    <image href="data:image/svg+xml;base64,${mascot}" x="305" y="870" width="596" height="574"/>
    <g font-family="Pretendard" text-anchor="middle" fill="#4821AE">
      <text x="603" y="660" font-size="60" font-weight="600">${title}</text>
      <text x="603" y="1590" font-size="44">앱 화면 캡처 영역</text>
      <text x="603" y="1670" font-size="32" fill="#505050">실제 화면은 곧 만나요</text>
    </g>
  </svg>`;
  const result = new Resvg(svg, { font: { fontFiles: [fontFile], loadSystemFonts: false } }).render();
  await writeFile(target, result.asPng());
}
await rm(fontDirectory, { recursive: true });
