<script setup lang="ts">
import AppButton from '~/components/AppButton/AppButton.vue';
import { links } from '~/config/links';

const baseURL = useRuntimeConfig().app.baseURL;
const brand = {
  wordmark: `${baseURL}brand/wordmark.svg`,
  icon: `${baseURL}brand/app-icon.svg`,
};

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
    ios: '홈 화면 최대 8개, 잠금화면 2개',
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
const previewItems = [
  { name: '노트북', done: true },
  { name: '사원증', done: false },
  { name: '충전기', done: false },
  { name: '에어팟', done: false },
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
</script>

<template>
  <div class="home">
    <header class="home__header">
      <a class="home__brand" href="#top" aria-label="PackPing 처음으로">
        <img :src="brand.wordmark" width="1220" height="320" alt="PackPing" />
      </a>
      <nav class="home__nav" aria-label="메인 메뉴">
        <a href="#how">사용 방법</a><a href="#platforms">지원 기능</a
        ><a href="#privacy">개인정보</a>
      </nav>
    </header>
    <main id="top">
      <section class="home__hero" aria-labelledby="hero-title">
        <div class="home__hero-copy">
          <p class="home__eyebrow">가벼운 외출의 시작</p>
          <h1 id="hero-title">나가기 전에,<br />챙겼어요?</h1>
          <p class="home__lead">
            챙길 물건을 미리 적어두세요. 장소를 떠날 때 아직 체크하지 않은
            물건을 알려드려요.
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
        <div
          class="home__preview"
          aria-label="사용 예시: 사원증, 충전기, 에어팟 세 개가 남은 준비물 목록"
        >
          <div class="home__preview-top">
            <img class="home__preview-wordmark" :src="brand.wordmark" width="1220" height="320" alt="PackPing" />
            <img class="home__preview-icon" :src="brand.icon" width="512" height="512" alt="보라색 가방을 멘 PackPing 캐릭터" />
          </div>
          <p class="home__preview-label">내일 아침, 가볍게 나가요</p>
          <h2>집 <span>3개 남음</span></h2>
          <div
            v-for="item in previewItems"
            :key="item.name"
            class="home__sample"
            :class="{ 'home__sample--done': item.done }"
          >
            <span aria-hidden="true">{{ item.done ? '✓' : '○' }}</span>
            <s v-if="item.done">{{ item.name }}</s><strong v-else>{{
              item.name
            }}</strong>
            <small>{{ item.done ? '챙겼어요' : '챙길 차례' }}</small>
          </div>
          <div class="home__notification">
            <span aria-hidden="true">↗</span>
            <div>
              <strong>사원증 챙겼어요?</strong>
              <p>집을 떠나기 전, 한 번 더 확인해요.</p>
            </div>
          </div>
          <p class="home__preview-note">
            홈 화면 목록과 모바일 위치 알림 사용 예시
          </p>
        </div>
      </section>
      <section id="how" class="home__section" aria-labelledby="how-title">
        <p class="home__eyebrow">적어두고, 챙기고, 체크해요</p>
        <h2 id="how-title">어디서든, 놓고 오는 일 없도록.</h2>
        <div class="home__examples">
          <article
            v-for="example in examples"
            :key="example.number"
            class="home__example"
          >
            <span class="home__number">{{ example.number }}</span>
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
        <div class="home__table-wrap">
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
      <section class="home__closing">
        <h2>다음 외출은 조금 더 가볍게.</h2>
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
