import assert from 'node:assert/strict';
import { readFile, readdir, stat } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import test from 'node:test';

const root = fileURLToPath(new URL('../.output/public/', import.meta.url));
const html = await readFile(path.join(root, 'index.html'), 'utf8');
const body = html.replace(/<script\b[^>]*>[\s\S]*?<\/script>/g, '').replace(/<style\b[^>]*>[\s\S]*?<\/style>/g, '');
const attrs = (tag) => Object.fromEntries(Array.from(tag.matchAll(/([\w:-]+)="([^"]*)"/g), (match) => [match[1], match[2]]));

test('Pages의 모든 자산과 링크는 소문자 저장소 경로를 사용한다', () => {
  assert.ok(html.includes('/packping/'));
  assert.ok(!html.includes('/PackPing/'));
});

test('정적 HTML에 본문, 접근성 탐색점과 질문의 답변을 포함한다', () => {
  assert.match(html, /<html[^>]*lang="ko"/);
  assert.equal((body.match(/<main\b/g) || []).length, 1);
  assert.equal((body.match(/<h1\b/g) || []).length, 1);
  assert.match(body, /class="home__skip" href="#top"/);
  assert.match(body, /<main[^>]*id="top"[^>]*tabindex="-1"/);
  assert.match(body, /role="region"[^>]*aria-labelledby="platforms-title"[^>]*tabindex="0"/);
  assert.match(body, /<th scope="row">/);
  assert.match(body, /로그인 없이 웹에서 시작할 수 있고/);
  assert.match(body, /브라우저에 저장돼요/);
});

test('모든 로컬 이미지가 존재하며 크기와 대체 텍스트를 제공한다', async () => {
  for (const match of body.matchAll(/<img\b[^>]*>/g)) {
    const image = attrs(match[0]);
    assert.ok('alt' in image, `${image.src}: 대체 텍스트 누락`);
    assert.ok(Number(image.width) > 0 && Number(image.height) > 0, `${image.src}: 크기 누락`);
    assert.ok(image.src.startsWith('/packping/'));
    await stat(path.join(root, image.src.slice('/packping/'.length)));
    for (const source of (image.srcset || '').split(',').filter(Boolean)) {
      await stat(path.join(root, source.trim().split(' ')[0].slice('/packping/'.length)));
    }
  }
});

test('모든 본문 바로가기와 사용 단계 링크에 대상이 있다', () => {
  const ids = Array.from(body.matchAll(/\bid="([^"]+)"/g), (match) => match[1]);
  assert.equal(new Set(ids).size, ids.length, '중복 ID');
  for (const match of body.matchAll(/href="#([^"]+)"/g)) assert.ok(ids.includes(match[1]), match[1]);
  for (let step = 1; step <= 3; step++) assert.ok(ids.includes(`guide-step-${step}`));
});

test('canonical과 소셜 메타, FAQ 구조화 데이터가 본문과 일치한다', async () => {
  const canonical = Array.from(html.matchAll(/<link\b[^>]*>/g), (match) => attrs(match[0])).filter((link) => link.rel === 'canonical');
  assert.equal(canonical.length, 1);
  assert.equal(canonical[0].href, 'https://yheun03.github.io/packping/');
  const meta = Array.from(html.matchAll(/<meta\b[^>]*>/g), (match) => attrs(match[0]));
  assert.equal(meta.find((item) => item.property === 'og:url')?.content, canonical[0].href);
  assert.match(meta.find((item) => item.property === 'og:image')?.content || '', /brand\/social\.png$/);
  const data = JSON.parse(html.match(/<script[^>]*type="application\/ld\+json"[^>]*>([\s\S]*?)<\/script>/)?.[1] || 'null');
  const faq = data['@graph'].find((item) => item['@type'] === 'FAQPage');
  assert.ok(faq.mainEntity.length >= 4);
  for (const question of faq.mainEntity) {
    assert.ok(body.includes(question.name), question.name);
    assert.ok(body.includes(question.acceptedAnswer.text), question.name);
  }
  const sitemap = await readFile(path.join(root, 'sitemap.xml'), 'utf8');
  assert.ok(sitemap.includes(`<loc>${canonical[0].href}</loc>`));
  await stat(path.join(root, 'brand/social.png'));
});

test('폰트와 목업 프레임의 전송 크기가 예산 이내다', async () => {
  const fonts = (await readdir(path.join(root, '_nuxt'))).filter((file) => file.endsWith('.woff2'));
  const sizes = await Promise.all(fonts.map((file) => stat(path.join(root, '_nuxt', file))));
  assert.equal(fonts.length, 2);
  assert.ok(sizes.reduce((sum, file) => sum + file.size, 0) < 100_000, '폰트 합계 100KB 초과');
  assert.ok((await stat(path.join(root, 'mockups/iphone-16-pro-480.webp'))).size < 25_000);
});

test('GSAP은 초기 HTML의 다운로드 힌트에서 제외한다', async () => {
  const assets = await readdir(path.join(root, '_nuxt'));
  const scripts = await Promise.all(assets.filter((file) => file.endsWith('.js')).map(async (file) => ({file, content: await readFile(path.join(root, '_nuxt', file), 'utf8')})));
  const gsap = scripts.find((script) => script.content.includes('gsap.com'));
  assert.ok(gsap, 'GSAP 청크 누락');
  const hints = Array.from(html.matchAll(/<link\b[^>]*>/g), (match) => attrs(match[0]));
  assert.ok(!hints.some((link) => ['preload', 'modulepreload', 'prefetch'].includes(link.rel) && link.href?.endsWith(gsap.file)), 'GSAP이 초기 로드에 포함됨');
});

test('메모지, 보조문구와 버튼 텍스트 대비는 4.5:1 이상이다', async () => {
  const scss = await readFile(new URL('../assets/scss/main.scss', import.meta.url), 'utf8');
  const tokens = await readFile(new URL('../assets/scss/abstract/_tokens.scss', import.meta.url), 'utf8');
  const color = (name) => scss.match(new RegExp(`\\$${name}:\\s*(#[a-f0-9]{6})`, 'i'))[1];
  const muted = tokens.match(/'03-gray':\s*(#[a-f0-9]{6})/i)[1];
  const brand = tokens.match(/'main':\s*(#[a-f0-9]{6})/i)[1];
  const luminance = (hex) => {
    const rgb = hex.slice(1).match(/../g).map((channel) => parseInt(channel, 16) / 255);
    const linear = rgb.map((value) => value <= .04045 ? value / 12.92 : ((value + .055) / 1.055) ** 2.4);
    return linear[0] * .2126 + linear[1] * .7152 + linear[2] * .0722;
  };
  for (const [label, foreground, background] of [
    ['본문', color('ink'), color('paper')],
    ['보조문구', muted, color('paper')],
    ['체험 메모', color('ink'), color('note')],
    ['체크한 항목과 초기화', muted, color('note')],
    ['강조 버튼', color('ink'), color('yellow')],
    ['링크와 단계 번호', brand, color('paper')],
  ]) {
    const values = [luminance(foreground), luminance(background)];
    const ratio = (Math.max(...values) + .05) / (Math.min(...values) + .05);
    assert.ok(ratio >= 4.5, `${label}: ${ratio.toFixed(2)}:1`);
  }
});
