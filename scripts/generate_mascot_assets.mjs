import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const require = createRequire(new URL('../website/package.json', import.meta.url));
const { Resvg } = require('@resvg/resvg-js');
const master = fs.readFileSync(path.join(root, 'website/public/brand/chaenggimi.svg'), 'utf8');
const face = (eyes, mouth) => `<g id="face" fill="#292A35">${eyes}${mouth}</g>`;
const eyes = '<ellipse cx="229" cy="222" rx="12" ry="19"/><ellipse cx="308" cy="220" rx="12" ry="19"/>';
const smile = '<path d="M254 258Q270 278 286 256" fill="none" stroke="#292A35" stroke-width="7" stroke-linecap="round"/>';
const happyEyes = '<path d="M215 226Q229 203 243 224M294 224Q308 201 322 222" fill="none" stroke="#292A35" stroke-width="8" stroke-linecap="round"/>';
const blush = '<ellipse cx="202" cy="252" rx="17" ry="9" fill="#F4B8A6" opacity=".6"/><ellipse cx="335" cy="250" rx="17" ry="9" fill="#F4B8A6" opacity=".6"/>';
const stroke = 'fill="none" stroke="url(#logo-cream)" stroke-width="32" stroke-linecap="round" stroke-linejoin="round"';
const poses = {
  wave: {
    label: '웃으며 손을 흔드는 챙김이',
    face: face(eyes, smile + blush),
    arms: `<g data-mascot-arm="wave"><path d="M400 290Q462 275 452 204" ${stroke}/><path d="M452 204L442 176M452 204L461 172M452 204L476 184" fill="none" stroke="url(#logo-cream)" stroke-width="13" stroke-linecap="round"/></g>`,
  },
  think: {
    label: '고개를 기울이고 턱에 손을 댄 챙김이',
    face: face('<ellipse cx="234" cy="217" rx="12" ry="17"/><ellipse cx="313" cy="215" rx="12" ry="17"/><path d="M213 184L241 180M295 176L322 183" fill="none" stroke="#292A35" stroke-width="6" stroke-linecap="round"/>', '<path d="M260 261Q271 256 282 260" fill="none" stroke="#292A35" stroke-width="6" stroke-linecap="round"/>'),
    arms: `<g data-mascot-arm="think"><path d="M400 305Q384 338 349 310L312 274" fill="none" stroke="#FFE8C3" stroke-width="32" stroke-linecap="round"/><ellipse cx="309" cy="270" rx="21" ry="18" fill="#FFE8C3" stroke="#E8CCA6" stroke-width="2"/></g>`,
  },
  point: {
    label: '가리키는 손짓으로 안내하는 챙김이',
    face: face(eyes, smile),
    arms: `<g data-mascot-arm="point"><path d="M401 296Q440 308 465 274" ${stroke}/><path d="M465 274L491 250" fill="none" stroke="url(#logo-cream)" stroke-width="16" stroke-linecap="round"/><ellipse cx="464" cy="279" rx="21" ry="18" fill="url(#logo-cream)"/></g>`,
  },
  celebrate: {
    label: '눈웃음을 짓고 두 손을 들며 기뻐하는 챙김이',
    face: face(happyEyes, '<path d="M250 254Q270 297 290 252Z"/>' + blush),
    arms: `<g data-mascot-arm="celebrate"><path d="M123 275Q75 246 86 191M402 273Q457 236 447 181" ${stroke}/><circle cx="86" cy="187" r="21" fill="url(#logo-cream)"/><circle cx="447" cy="177" r="21" fill="url(#logo-cream)"/></g>`,
    accents: '<g data-mascot-sparkle="" fill="none" stroke="#F59917" stroke-width="7" stroke-linecap="round"><path d="M99 112L88 90M145 104L149 80M426 91L438 68M461 120L485 110"/></g>',
  },
};

const write = (name, data) => {
  const target = path.join(root, name);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, data);
};
for (const [name, pose] of Object.entries(poses)) {
  let svg = master
    .replace('width="415" height="400" viewBox="50 65 415 400"', 'width="490" height="440" viewBox="40 35 490 440"')
    .replace(/<title[^>]*>[\s\S]*?<\/title>/, `<title id="logo-title">${pose.label}</title>`)
    .replace(/<g id="face"[\s\S]*?<\/g>/, pose.face)
    .replace('  </g>\n</svg>', `    ${pose.arms}\n    ${pose.accents || ''}\n  </g>\n</svg>`);
  write(`website/assets/mascot/${name}.svg`, svg);
  // Flutter에서는 몸과 팔을 따로 움직입니다. 공통 좌표와 투명 여백을 유지합니다.
  const body = svg.replace(pose.arms, '').replace(pose.accents || '<!-- no accents -->', '');
  const defs = svg.match(/<defs>[\s\S]*?<\/defs>/)[0];
  const arms = `<svg xmlns="http://www.w3.org/2000/svg" width="490" height="440" viewBox="40 35 490 440">${defs}<g transform="rotate(-9 256 264)">${pose.arms}${pose.accents || ''}</g></svg>`;
  for (const [part, source] of [['body', body], ['arms', arms]]) {
    write(`apps/pack_ping/assets/brand/mascot/${name}-${part}.png`, new Resvg(source, { fitTo: { mode: 'width', value: 392 } }).render().asPng());
  }
}
console.log('챙김이 표정 4종과 몸, 팔 에셋을 생성했습니다.');
