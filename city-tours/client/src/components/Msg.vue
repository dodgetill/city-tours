<script setup>
defineProps({ error: String, ok: String });
</script>
<template>
  <p v-if="error" class="msg-err">{{ error }}</p>
  <p v-if="ok" class="msg-ok">{{ ok }}</p>
</template>
