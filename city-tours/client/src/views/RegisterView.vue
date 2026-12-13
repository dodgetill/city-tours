<script setup>
import { reactive, ref } from 'vue';
import { useRouter } from 'vue-router';
import { api, setAuth } from '../api.js';
import Msg from '../components/Msg.vue';
const router = useRouter();
const f = reactive({ fullName: '', email: '', phone: '', password: '' });
const error = ref('');
async function submit() {
  error.value = '';
  const body = { ...f };
  if (!body.phone) delete body.phone; // пустой телефон не отправляем
  try {
    setAuth(await api('/auth/register', { method: 'POST', body }));
    router.push('/');
  } catch (e) { error.value = e.message; }
}
</script>
<template>
  <form class="card narrow" @submit.prevent="submit">
    <h2>Регистрация</h2>
    <label>Имя</label><input v-model.trim="f.fullName" required minlength="2" />
    <label>Email</label><input v-model.trim="f.email" type="email" required />
    <label>Телефон (необязательно)</label><input v-model.trim="f.phone" placeholder="+79001234567" />
    <label>Пароль (от 8 символов)</label><input v-model="f.password" type="password" required minlength="8" />
    <Msg :error="error" />
    <button class="btn">Создать аккаунт</button>
  </form>
</template>
