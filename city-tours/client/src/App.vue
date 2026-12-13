<script setup>
import { useRouter } from 'vue-router';
import { auth, setAuth } from './api.js';
const router = useRouter();
function logout() {
  setAuth(null);
  router.push('/');
}
</script>

<template>
  <header class="topbar">
    <RouterLink to="/" class="brand">🏛 Городские экскурсии</RouterLink>
    <nav>
      <RouterLink to="/">Каталог</RouterLink>
      <RouterLink v-if="auth.user?.role === 'tourist'" to="/my">Мои записи</RouterLink>
      <RouterLink v-if="auth.user?.role === 'guide'" to="/guide">Мои экскурсии</RouterLink>
      <RouterLink v-if="auth.user?.role === 'admin'" to="/admin">Админка</RouterLink>
      <template v-if="auth.user">
        <span class="muted">{{ auth.user.fullName }}</span>
        <button class="btn small" @click="logout">Выйти</button>
      </template>
      <template v-else>
        <RouterLink to="/login">Войти</RouterLink>
        <RouterLink to="/register">Регистрация</RouterLink>
      </template>
    </nav>
  </header>
  <main class="container"><RouterView /></main>
</template>
