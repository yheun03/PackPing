import { site } from './config/site';

const baseURL = '/PackPing/';

export default defineNuxtConfig({
  ssr: true,
  nitro: { prerender: { ignore: ['/PackPing/app/', '/app/'] } },
  devtools: { enabled: false },
  hooks: {
    'build:manifest': (manifest) => {
      // GSAP은 사용자 동작 설정을 확인한 뒤 불러옵니다. SSR의 자동 미리받기에서도 제외합니다.
      for (const chunk of Object.values(manifest)) {
        if (chunk.dynamicImports) {
          chunk.dynamicImports = chunk.dynamicImports.filter((id) => !id.includes('/gsap/'));
        }
      }
    },
  },
  css: ['~/assets/scss/main.scss'],
  app: {
    baseURL,
    head: {
      htmlAttrs: { lang: 'ko' },
      title: site.title,
      link: [
        { rel: 'icon', type: 'image/svg+xml', href: `${baseURL}brand/app-icon.svg` },
        { rel: 'icon', type: 'image/png', sizes: '32x32', href: `${baseURL}favicon.png` },
        { rel: 'apple-touch-icon', sizes: '180x180', href: `${baseURL}apple-touch-icon.png` },
      ],
      meta: [
        {
          name: 'description',
          content: site.description,
        },
      ],
    },
  },
});
