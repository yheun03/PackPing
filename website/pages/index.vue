<script setup>
const platforms = [
  { name: 'iOS', status: '개발 준비 중' },
  { name: 'Android', status: '개발 준비 중' },
  { name: '웹', status: '개발 준비 중' },
];
</script>

<template>
  <main class="home">
    <p class="home__brand">PackPing</p>
    <h1 class="home__title">나가기 전에, 챙겼어요?</h1>
    <p class="home__description">
      챙길 물건을 미리 적어두세요. 장소를 떠날 때 아직 체크하지 않은 물건을 알려드려요.
    </p>
    <ul class="home__platforms">
      <li v-for="platform in platforms" :key="platform.name" class="home__platform">
        <strong>{{ platform.name }}</strong>
        <span>{{ platform.status }}</span>
      </li>
    </ul>
  </main>
</template>
