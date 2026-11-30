export default defineNuxtConfig({
  ssr: true,
  nitro: { prerender: { ignore: ['/PackPing/app/', '/app/'] } },
  devtools: { enabled: false },
  css: ['~/assets/scss/main.scss'],
  app: {
    baseURL: '/PackPing/',
    head: {
      htmlAttrs: { lang: 'ko' },
      title: 'PackPing',
      meta: [
        {
          name: 'description',
          content: '나가기 전에, 챙겼어요? PackPing 준비물 체크리스트',
        },
      ],
    },
  },
});
