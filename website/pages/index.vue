<script setup lang="ts">
import AppButton from '~/components/AppButton/AppButton.vue';
import PhoneMockup from '~/components/PhoneMockup/PhoneMockup.vue';
import { screenshots } from '~/config/screenshots';
import { links } from '~/config/links';
import { site } from '~/config/site';
import type { gsap as Gsap } from 'gsap';

const page = ref<HTMLElement | null>(null);
let stopAnimations = () => {};

onMounted(() => {
  // 본문은 처음부터 표시합니다. 동작 줄이기를 켠 경우 GSAP도 받지 않습니다.
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;

  let disposed = false;
  let idleId: number | undefined;
  let timerId: number | undefined;
  let motion: ReturnType<typeof Gsap.matchMedia> | undefined;
  const animate = async () => {
    if (disposed) return;
    try {
      const { gsap } = await import('gsap');
      if (disposed || !page.value) return;
      motion = gsap.matchMedia();
      motion.add('(prefers-reduced-motion: no-preference)', (context) => {
        gsap.from('.home__hero-visual', { y: 24, duration: 0.8, ease: 'power2.out', clearProps: 'transform' });
        gsap.from('.home__mascot', { y: 28, rotation: -5, duration: 1, ease: 'back.out(1.3)', clearProps: 'transform' });

        const observer = new IntersectionObserver((entries) => {
          for (const entry of entries) {
            if (!entry.isIntersecting) continue;
            context.add(() => {
              gsap.from(entry.target, { y: 24, duration: 0.65, ease: 'power2.out', clearProps: 'transform' });
            });
            observer.unobserve(entry.target);
          }
        }, { threshold: 0.15 });
        page.value?.querySelectorAll('.home__guide-step, .home__example, .home__closing').forEach((element) => observer.observe(element));
        return () => observer.disconnect();
      }, page.value);
    } catch {
      // 애니메이션 파일을 받지 못해도 본문은 그대로 이용할 수 있습니다.
    }
  };
  const schedule = () => {
    if ('requestIdleCallback' in window) {
      idleId = window.requestIdleCallback(() => { void animate(); }, { timeout: 2000 });
    } else {
      timerId = window.setTimeout(() => { void animate(); }, 200);
    }
  };
  if (document.readyState === 'complete') schedule();
  else window.addEventListener('load', schedule, { once: true });

  stopAnimations = () => {
    disposed = true;
    window.removeEventListener('load', schedule);
    if (idleId !== undefined) window.cancelIdleCallback(idleId);
    if (timerId !== undefined) window.clearTimeout(timerId);
    motion?.revert();
  };
});
onBeforeUnmount(() => stopAnimations());

const baseURL = useRuntimeConfig().app.baseURL;
const brand = {
  wordmark: `${baseURL}brand/wordmark.svg`,
  icon: `${baseURL}brand/app-icon.svg`,
  mascot: `${baseURL}brand/chaenggimi.svg`,
};

useSeoMeta({
  title: site.title,
  description: site.description,
  ogType: 'website',
  ogSiteName: site.name,
  ogTitle: site.title,
  ogDescription: site.description,
  ogUrl: site.url,
  ogLocale: 'ko_KR',
  ogImage: `${site.url}brand/social.png`,
  ogImageWidth: 1200,
  ogImageHeight: 630,
  ogImageAlt: 'PackPing 로고와 보라색 가방을 멘 마스코트 챙김이',
  twitterCard: 'summary_large_image',
  twitterTitle: site.title,
  twitterDescription: site.description,
  twitterImage: `${site.url}brand/social.png`,
  twitterImageAlt: 'PackPing 로고와 마스코트 챙김이',
});

const guideSteps = [
  {
    title: '어디서 챙길까요?',
    text: '집, 회사, 카페처럼 물건을 챙길 장소를 등록해요. 현재 위치나 주소로 찾을 수 있고, 장소 이름만 저장해도 괜찮아요.',
    tip: '처음이라면 집부터 등록해봐요.',
    label: '장소 등록',
    example: '집',
    screen: screenshots.place,
  },
  {
    title: '무엇을 챙길까요?',
    text: '챙길 물건이나 할 일을 적고 장소를 골라요. 사원증 챙기기부터 창문 닫기까지, 나가기 전에 필요한 것을 모아두세요.',
    tip: '물건뿐 아니라 할 일도 적을 수 있어요.',
    label: '물건과 할 일 추가',
    example: '사원증 챙기기 / 창문 닫기',
    screen: screenshots.home,
  },
  {
    title: '챙겼다면 체크!',
    text: '챙긴 물건과 끝낸 할 일을 눌러 완료해요. 잘못 체크했다면 완료 목록을 펼쳐 취소할 수 있어요. 남은 목록을 확인하고 가볍게 나가요.',
    tip: '모바일에서는 장소 이탈 알림도 켜보세요.',
    label: '완료 체크',
    example: '사원증 챙겼어요!',
    screen: screenshots.checklist,
  },
];
const questions = [
  {
    title: 'PackPing은 어떤 앱인가요?',
    text: 'PackPing은 장소마다 챙길 물건과 해야 할 일을 적고, 외출 전에 확인하는 체크리스트 앱이에요. 로그인 없이 웹에서 시작할 수 있고, 모바일 앱은 출시 준비 중이에요.',
  },
  {
    title: '웹에서도 챙김이가 알림을 보내주나요?',
    text: '웹에서는 직접 목록을 확인하고 체크해요. 장소 이탈 알림은 모바일 앱에서 위치와 알림 권한을 켜야 사용할 수 있어요. 모바일 앱은 출시 준비 중이에요.',
  },
  {
    title: '위치 권한을 꼭 허용해야 하나요?',
    text: '아니요. 장소 이름만 등록해서 목록을 정리할 수 있어요. 모바일에서 장소 이탈 알림을 쓰려면 위치와 알림 권한이 필요하며, 감지 시점은 기기 상태에 따라 늦어질 수 있어요.',
  },
  {
    title: '다른 기기에서도 같은 목록을 볼 수 있나요?',
    text: '목록은 모바일에서는 해당 기기에, 웹에서는 해당 브라우저에 저장돼요. 기기 간 자동 동기화는 지원하지 않아요. 앱이나 브라우저 데이터를 삭제하면 복구할 수 없으니 주의해주세요.',
  },
];
const examples = [
  {
    number: '01',
    place: '집에서 사원증',
    text: '전날 밤, 집에 노트북과 사원증을 적어두세요. 노트북만 체크하고 나왔다면 사원증을 다시 알려드려요.',
    items: ['노트북', '사원증'],
  },
  {
    number: '02',
    place: '카페에서 충전기',
    text: '잠깐 머무는 곳에서도 잊지 않게. 카페를 등록하고 충전기를 적어두면 나갈 때 한 번 더 확인할 수 있어요.',
    items: ['충전기', '이어폰'],
  },
];
const features = [
  {
    name: '현재 위치와 주소로 장소 선택',
    ios: '지원',
    android: '지원',
    web: '지원',
  },
  { name: '물건과 장소 관리', ios: '지원', android: '지원', web: '지원' },
  { name: '완료와 완료 취소', ios: '지원', android: '지원', web: '지원' },
  {
    name: '로컬 데이터 저장',
    ios: '해당 기기',
    android: '해당 기기',
    web: '해당 브라우저',
  },
  {
    name: '위젯에서 확인과 완료',
    ios: '홈 화면 최대 6개, 잠금화면 대표 항목 1개',
    android: '홈 화면에서 전체 목록 스크롤',
    web: '미지원',
  },
  {
    name: '장소 이탈 알림',
    ios: '위치와 알림 권한 필요',
    android: '위치와 알림 권한 필요',
    web: '미지원',
  },
];
const stores = [
  { name: 'App Store', url: links.appStore },
  { name: 'Google Play', url: links.googlePlay },
];
const privacy = [
  {
    title: '준비물은 내 기기에',
    text: '로그인과 서버 없이 사용해요. 모바일은 해당 기기에, 웹은 현재 브라우저에 저장해요. 기기를 바꾸면 자동으로 나타나지 않아요.',
  },
  {
    title: '위치는 알림을 위해서만',
    text: '현재 위치는 버튼을 누를 때 한 번 확인해요. 주소 검색은 모바일의 Apple 또는 Google 서비스, 웹의 Photon 서비스로 검색어를 보내요. 선택한 장소는 기기에 저장하고 모바일에서 이탈 알림에 사용해요. 권한을 거부해도 목록은 쓸 수 있어요.',
  },
  {
    title: '삭제도 직접, 간단하게',
    text: '앱의 모든 데이터 삭제를 누르면 준비물과 장소를 지우고 위치 감시를 해제해요. 웹은 브라우저의 사이트 데이터 삭제로도 지울 수 있어요. 브라우저 데이터 삭제나 앱 삭제 시 복구할 수 없어요.',
  },
];

// 질문과 답변, 사용 단계는 화면에 표시하는 데이터와 같은 원본을 사용합니다.
useHead({
  link: [
    { rel: 'canonical', href: site.url },
    { rel: 'sitemap', type: 'application/xml', href: `${baseURL}sitemap.xml` },
  ],
  script: [{
    key: 'packping-structured-data',
    type: 'application/ld+json',
    innerHTML: JSON.stringify({
      '@context': 'https://schema.org',
      '@graph': [
        { '@type': 'WebSite', '@id': `${site.url}#website`, name: site.name, url: site.url, inLanguage: 'ko' },
        {
          '@type': 'WebPage', '@id': `${site.url}#webpage`, name: site.title,
          url: site.url, description: site.description, inLanguage: 'ko',
          isPartOf: { '@id': `${site.url}#website` },
          about: { '@id': `${site.url}#app` },
          hasPart: [{ '@id': `${site.url}#faq` }, { '@id': `${site.url}#how` }],
        },
        {
          '@type': 'WebApplication', '@id': `${site.url}#app`, name: site.name,
          url: `${site.url}app/`, applicationCategory: 'ProductivityApplication',
          operatingSystem: 'Web browser', inLanguage: 'ko',
          description: questions[0].text,
          featureList: ['장소별 물건과 할 일 관리', '완료와 완료 취소', '브라우저에 데이터 저장', '로그인 없이 사용'],
        },
        {
          '@type': 'FAQPage', '@id': `${site.url}#faq`, inLanguage: 'ko',
          mainEntity: questions.map((question) => ({
            '@type': 'Question', name: question.title,
            acceptedAnswer: { '@type': 'Answer', text: question.text },
          })),
        },
        {
          '@type': 'HowTo', '@id': `${site.url}#how`, name: 'PackPing 시작하는 방법',
          inLanguage: 'ko', step: guideSteps.map((step, index) => ({
            '@type': 'HowToStep', position: index + 1, name: step.title,
            text: step.text, url: `${site.url}#guide-step-${index + 1}`,
          })),
        },
      ],
    }).replace(/</g, '\\u003c'),
  }],
});
</script>

<template>
  <div ref="page" class="home">
    <a class="home__skip" href="#top">본문 바로가기</a>
    <header class="home__header">
      <a class="home__brand" href="#top" aria-label="PackPing 처음으로">
        <img :src="brand.wordmark" width="1220" height="320" alt="PackPing" />
      </a>
      <nav class="home__nav" aria-label="메인 메뉴">
        <a href="#how">챙김이 가이드</a><a href="#platforms">지원 기능</a
        ><a href="#privacy">개인정보</a><a href="#faq">자주 묻는 질문</a>
      </nav>
    </header>
    <main id="top" tabindex="-1">
      <section class="home__hero" aria-labelledby="hero-title">
        <div class="home__hero-copy">
          <p class="home__eyebrow">챙김이와 함께, 가벼운 외출의 시작</p>
          <h1 id="hero-title">가볍게 나가요.<br />챙김이와 함께.</h1>
          <p class="home__lead">
            PackPing은 장소마다 챙길 물건과 할 일을 적고,
            외출 전에 확인하는 체크리스트 앱이에요.
          </p>
          <AppButton
            :href="links.webApp"
            variant="fill"
            tone="primary"
            size="xl"
            >웹에서 사용하기
            <template #iconRight
              ><span aria-hidden="true">↗</span></template
            ></AppButton
          >
          <p class="home__caption">
            설치 없이 시작하세요. 이 브라우저에만 저장돼요.
          </p>
          <div class="home__stores">
            <template v-for="store in stores" :key="store.name"
              ><a v-if="store.url" :href="store.url">{{ store.name }}</a
              ><span v-else
                >{{ store.name }} <small>출시 준비 중</small></span
              ></template
            >
          </div>
        </div>
        <div class="home__hero-visual">
          <div class="home__phone-stage">
            <div class="home__phone home__phone--back">
              <PhoneMockup v-bind="screenshots.place" eager />
            </div>
            <div class="home__phone home__phone--front">
              <PhoneMockup v-bind="screenshots.home" eager />
            </div>
            <img class="home__mascot" :src="brand.mascot" width="415" height="400" alt="보라색 가방을 멘 외출 준비 친구 챙김이" decoding="async" />
            <p class="home__speech"><strong>챙길 건 내가 기억할게!</strong><span>너는 가볍게 나가요.</span></p>
          </div>
          <p class="home__preview-note">앱 화면 캡처가 들어갈 예시 영역이에요. 모바일 앱은 출시 준비 중이에요.</p>
        </div>
      </section>
      <section id="how" class="home__section" aria-labelledby="how-title">
        <p class="home__eyebrow">챙김이의 첫 외출 가이드</p>
        <h2 id="how-title">세 번의 작은 준비면 충분해요.</h2>
        <p class="home__section-lead">처음 켰다면 이렇게 시작해요. 챙김이가 차근차근 알려줄게요.</p>
        <ol class="home__guide">
          <li v-for="(step, index) in guideSteps" :id="`guide-step-${index + 1}`" :key="step.title" class="home__guide-step">
            <span class="home__guide-label">STEP {{ index + 1 }} / {{ step.label }}</span>
            <div class="home__guide-scene">
              <PhoneMockup v-bind="step.screen" />
              <span class="home__guide-example">{{ step.example }}</span>
            </div>
            <h3>{{ step.title }}</h3>
            <p>{{ step.text }}</p>
            <p class="home__guide-tip">챙김이 TIP <span>{{ step.tip }}</span></p>
          </li>
        </ol>
        <p class="home__note">
          장소 이탈 알림은 모바일 앱에서만 지원해요. 위치와 알림 권한이 필요하며, 감지 시점은 기기 상태에 따라 늦어질 수 있어요.
        </p>
      </section>
      <section class="home__section" aria-labelledby="examples-title">
        <p class="home__eyebrow">챙김이와 함께하는 하루</p>
        <h2 id="examples-title">어디서든, 놓고 오는 일 없도록.</h2>
        <div class="home__examples">
          <article
            v-for="example in examples"
            :key="example.number"
            class="home__example"
          >
            <span class="home__number" aria-hidden="true">{{ example.number }}</span>
            <h3>{{ example.place }}</h3>
            <p>{{ example.text }}</p>
            <ul>
              <li v-for="item in example.items" :key="item">
                <span aria-hidden="true">□</span> {{ item }}
              </li>
            </ul>
          </article>
        </div>
        <p class="home__note">
          웹에서는 직접 체크해요. 장소 이탈 알림은 모바일 앱에서 위치와 알림
          권한을 켜야 사용할 수 있어요. 감지 시점은 기기 상태에 따라 늦어질 수
          있어요.
        </p>
      </section>
      <section
        id="platforms"
        class="home__section"
        aria-labelledby="platforms-title"
      >
        <p class="home__eyebrow">내가 쓰는 화면에서</p>
        <h2 id="platforms-title">하나의 습관, 세 가지 시작.</h2>
        <p id="platforms-hint" class="home__table-hint">작은 화면에서는 표를 좌우로 스크롤해 확인하세요. 키보드로는 표에 초점을 맞춘 뒤 방향키를 사용하세요.</p>
        <div class="home__table-wrap" role="region" aria-labelledby="platforms-title" aria-describedby="platforms-hint" tabindex="0">
          <table class="home__table">
            <caption>
              PackPing 플랫폼별 지원 기능
            </caption>
            <thead>
              <tr>
                <th scope="col">기능</th>
                <th scope="col">iOS</th>
                <th scope="col">Android</th>
                <th scope="col">웹</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="feature in features" :key="feature.name">
                <th scope="row">{{ feature.name }}</th>
                <td>{{ feature.ios }}</td>
                <td>{{ feature.android }}</td>
                <td>{{ feature.web }}</td>
              </tr>
            </tbody>
          </table>
        </div>
        <p class="home__note">
          모바일 앱은 출시 준비 중이며 실기기 검증이 필요해요. Android 위젯은 홈
          화면에서 사용해요. 알림과 잠금화면 표시 내용은 기기 권한과 설정에 따라
          달라요.
        </p>
      </section>
      <section
        id="privacy"
        class="home__section"
        aria-labelledby="privacy-title"
      >
        <p class="home__eyebrow">내 물건과 내 정보</p>
        <h2 id="privacy-title">필요한 만큼만, 내 손 안에.</h2>
        <div class="home__privacy">
          <article v-for="notice in privacy" :key="notice.title">
            <h3>{{ notice.title }}</h3>
            <p>{{ notice.text }}</p>
          </article>
        </div>
      </section>
      <section id="faq" class="home__section" aria-labelledby="faq-title">
        <div class="home__faq-heading">
          <img :src="brand.mascot" width="415" height="400" alt="" loading="lazy" />
          <div>
            <p class="home__eyebrow">챙김이에게 물어봐요</p>
            <h2 id="faq-title">시작하기 전, 궁금한 것들.</h2>
          </div>
        </div>
        <div class="home__faq">
          <details v-for="question in questions" :key="question.title">
            <summary>{{ question.title }}</summary>
            <p>{{ question.text }}</p>
          </details>
        </div>
      </section>
      <section class="home__closing">
        <img class="home__closing-mascot" :src="brand.mascot" width="415" height="400" alt="외출 준비를 마친 챙김이" loading="lazy" />
        <p class="home__eyebrow">챙김이, 외출 준비 완료!</p>
        <h2>다음 외출은 조금 더 가볍게.</h2>
        <p>지금 챙길 것 하나만 적어볼까요?</p>
        <AppButton :href="links.webApp" variant="fill" tone="primary" size="xl"
          >웹에서 사용하기
          <template #iconRight
            ><span aria-hidden="true">↗</span></template
          ></AppButton
        >
      </section>
    </main>
    <footer class="home__footer">
      <img class="home__footer-logo" :src="brand.wordmark" width="1220" height="320" alt="PackPing" loading="lazy" />
      <p>나가기 전, 나를 위한 작은 확인.</p>
      <a href="#privacy">개인정보 안내</a>
    </footer>
  </div>
</template>
