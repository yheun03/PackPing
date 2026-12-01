const baseURL = '/PackPing/';

export default defineNuxtConfig({
  ssr: true,
  nitro: { prerender: { ignore: ['/PackPing/app/', '/app/'] } },
  devtools: { enabled: false },
  css: ['~/assets/scss/main.scss'],
  app: {
    baseURL,
    head: {
      htmlAttrs: { lang: 'ko' },
      title: 'PackPing',
      link: [
        { rel: 'icon', type: 'image/svg+xml', href: `${baseURL}brand/app-icon.svg` },
        { rel: 'icon', type: 'image/png', sizes: '32x32', href: `${baseURL}favicon.png` },
        { rel: 'apple-touch-icon', sizes: '180x180', href: `${baseURL}apple-touch-icon.png` },
      ],
      meta: [
        {
          name: 'description',
          content: '나가기 전에, 챙겼어요? PackPing 준비물 체크리스트',
        },
      ],
    },
  },
});
