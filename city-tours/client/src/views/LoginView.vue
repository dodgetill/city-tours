<script setup>
import { ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { api, setAuth } from '../api.js';
import Msg from '../components/Msg.vue';
const route = useRoute(), router = useRouter();
const email = ref(''), password = ref(''), error = ref('');
async function submit() {
  error.value = '';
  try {
    const data = await api('/auth/login', { method: 'POST', body: { email: email.value, password: password.value } });
    setAuth(data);
    router.push(route.query.next || ({ admin: '/admin', guide: '/guide' }[data.user.role] || '/'));
  } catch (e) { error.value = e.message; }
}
</script>
<template>
  <form class="card narrow" @submit.prevent="submit">
    <h2>Вход</h2>
    <label>Email</label><input v-model.trim="email" type="email" required />
    <label>Пароль</label><input v-model="password" type="password" required />
    <Msg :error="error" />
    <button class="btn">Войти</button>
    <p class="muted">Нет аккаунта? <RouterLink to="/register">Регистрация</RouterLink></p>
  </form>
</template>
