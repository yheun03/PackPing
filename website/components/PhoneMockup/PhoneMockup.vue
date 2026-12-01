<script setup lang="ts">
defineProps({
  src: { type: String, required: true },
  alt: { type: String, required: true },
  eager: { type: Boolean, default: false },
});

const baseURL = useRuntimeConfig().app.baseURL;
</script>

<template>
  <div class="phone-mockup">
    <img
      class="phone-mockup__screen"
      :src="`${baseURL}${src}`"
      :alt="alt"
      width="1206"
      height="2622"
      :loading="eager ? 'eager' : 'lazy'"
      :fetchpriority="eager ? 'high' : 'auto'"
      decoding="async"
    />
    <img
      class="phone-mockup__frame"
      :src="`${baseURL}mockups/iphone-16-pro-480.webp`"
      :srcset="`${baseURL}mockups/iphone-16-pro-480.webp 480w, ${baseURL}mockups/iphone-16-pro-960.webp 960w`"
      sizes="(max-width: 767px) 200px, 280px"
      alt=""
      width="1406"
      height="2822"
      :loading="eager ? 'eager' : 'lazy'"
      decoding="async"
    />
  </div>
</template>
