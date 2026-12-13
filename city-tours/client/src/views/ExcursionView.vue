<script setup>
import { ref, onMounted } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { api, auth, fileUrl } from '../api.js';
import Msg from '../components/Msg.vue';

const route = useRoute();
const router = useRouter();
const ex = ref(null);
const groups = ref([]);
const seats = ref({}); // groupId -> выбранное число мест
const error = ref('');
const ok = ref('');

async function loadGroups() {
  const r = await api(`/groups?excursionId=${route.params.id}&limit=50`);
  groups.value = r.items;
}
onMounted(async () => {
  try {
    ex.value = await api(`/excursions/${route.params.id}`);
    await loadGroups();
  } catch (e) {
    error.value = e.message;
  }
});

async function book(g) {
  error.value = ok.value = '';
  if (!auth.user) return router.push({ path: '/login', query: { next: route.fullPath } });
  try {
    await api('/bookings', { method: 'POST', body: { groupId: g.id, seats: Number(seats.value[g.id] || 1) } });
    ok.value = 'Вы записаны! Запись появилась в разделе «Мои записи».';
    await loadGroups(); // обновляем число свободных мест
  } catch (e) {
    error.value = e.message;
  }
}
const fmt = (d) => new Date(d).toLocaleString('ru-RU', { dateStyle: 'full', timeStyle: 'short' });
</script>

<template>
  <Msg :error="error" :ok="ok" />
  <template v-if="ex">
    <h2>{{ ex.title }}</h2>
    <span class="badge">{{ ex.category?.name }}</span>
    <div class="gallery" v-if="ex.images.length">
      <img v-for="i in ex.images" :key="i.id" :src="fileUrl(i.url)" alt="" />
    </div>
    <p>{{ ex.description }}</p>
    <p class="muted">Длительность: {{ ex.durationMin }} мин · Сбор: {{ ex.meetingPoint }} · <b class="price">{{ ex.price }} ₽</b></p>

    <h3>Ближайшие даты</h3>
    <p v-if="!groups.length" class="muted">Пока нет запланированных групп</p>
    <div v-for="g in groups" :key="g.id" class="card row between">
      <div>
        {{ fmt(g.startsAt) }}<br /><span class="muted">свободно мест: {{ g.freeSeats }}</span>
      </div>
      <div v-if="!auth.user || auth.user.role === 'tourist'" class="row">
        <select v-model="seats[g.id]" style="width: 80px" :disabled="!g.freeSeats">
          <option v-for="n in Math.min(10, g.freeSeats)" :key="n" :value="n">{{ n }}</option>
        </select>
        <button class="btn" :disabled="!g.freeSeats" @click="book(g)">{{ g.freeSeats ? 'Записаться' : 'Мест нет' }}</button>
      </div>
    </div>
  </template>
</template>
