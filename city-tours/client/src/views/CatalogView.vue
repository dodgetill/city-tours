<script setup>
import { reactive, ref, onMounted, watch } from 'vue';
import { api } from '../api.js';
import Msg from '../components/Msg.vue';

const categories = ref([]);
const data = ref({ items: [], total: 0, page: 1, pages: 1 });
const error = ref('');
const f = reactive({ search: '', categoryId: '', dateFrom: '', dateTo: '', page: 1 });

async function load() {
  error.value = '';
  const q = new URLSearchParams({ page: f.page, limit: 9 });
  for (const k of ['search', 'categoryId', 'dateFrom', 'dateTo']) if (f[k]) q.set(k, f[k]);
  try {
    data.value = await api('/groups?' + q);
  } catch (e) {
    error.value = e.message;
  }
}
// при смене фильтра возвращаемся на 1 страницу
watch(() => [f.search, f.categoryId, f.dateFrom, f.dateTo], () => { f.page = 1; load(); });
onMounted(async () => {
  categories.value = await api('/categories').catch(() => []);
  load();
});
const fmt = (d) => new Date(d).toLocaleString('ru-RU', { dateStyle: 'medium', timeStyle: 'short' });
const go = (p) => { f.page = p; load(); };
</script>

<template>
  <h2>Ближайшие экскурсии</h2>
  <div class="card row">
    <input v-model.trim="f.search" placeholder="Поиск по названию" />
    <select v-model="f.categoryId">
      <option value="">Все категории</option>
      <option v-for="c in categories" :key="c.id" :value="c.id">{{ c.name }}</option>
    </select>
    <input type="date" v-model="f.dateFrom" title="С даты" />
    <input type="date" v-model="f.dateTo" title="По дату" />
  </div>
  <Msg :error="error" />
  <p v-if="!data.items.length && !error" class="muted">Ничего не найдено</p>
  <div class="grid">
    <div v-for="g in data.items" :key="g.id" class="card">
      <span class="badge">{{ g.category }}</span>
      <h3><RouterLink :to="`/excursions/${g.excursionId}`">{{ g.title }}</RouterLink></h3>
      <p class="muted">{{ fmt(g.startsAt) }}</p>
      <div class="row between">
        <span class="price">{{ g.price }} ₽</span>
        <span class="muted">мест: {{ g.freeSeats }} из {{ g.capacity }}</span>
      </div>
    </div>
  </div>
  <div v-if="data.pages > 1" class="row" style="margin-top: 12px">
    <button class="btn small ghost" :disabled="f.page <= 1" @click="go(f.page - 1)">←</button>
    <span class="muted">Страница {{ data.page }} из {{ data.pages }}</span>
    <button class="btn small ghost" :disabled="f.page >= data.pages" @click="go(f.page + 1)">→</button>
  </div>
</template>
