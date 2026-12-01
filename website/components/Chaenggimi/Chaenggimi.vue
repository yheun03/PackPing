<script setup lang="ts">
import { computed, useId } from 'vue';
import wave from '~/assets/mascot/wave.svg?raw';
import think from '~/assets/mascot/think.svg?raw';
import point from '~/assets/mascot/point.svg?raw';
import celebrate from '~/assets/mascot/celebrate.svg?raw';

const props = defineProps({
  pose: { type: String, default: 'wave' },
  alt: { type: String, default: '' },
});
const poses: Record<string, string> = { wave, think, point, celebrate };
const id = useId().replace(/:/g, '');
// 로컬 SVG만 사용하며 반복 배치 시 그라디언트와 접근성 ID가 충돌하지 않게 합니다.
const svg = computed(() =>
  (poses[props.pose] || wave)
    .replace(/id="([^"]+)"/g, (_, name) => `id="${id}-${name}"`)
    .replace(/url\(#([^)]+)\)/g, (_, name) => `url(#${id}-${name})`)
    .replace(/href="#([^"]+)"/g, (_, name) => `href="#${id}-${name}"`)
    .replace(/aria-labelledby="[^"]+"/, 'aria-hidden="true"'),
);
</script>

<template>
  <span
    class="chaenggimi"
    :data-mascot-pose="pose"
    :role="alt ? 'img' : undefined"
    :aria-label="alt || undefined"
    :aria-hidden="alt ? undefined : true"
    v-html="svg"
  />
</template>
