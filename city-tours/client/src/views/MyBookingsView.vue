<script setup>
import { ref, onMounted } from 'vue';
import { api } from '../api.js';
import Msg from '../components/Msg.vue';
const items = ref([]), error = ref(''), ok = ref('');
const labels = { confirmed: 'подтверждена', cancelled: 'отменена', attended: 'посещена' };
const load = async () => { try { items.value = await api('/bookings/my'); } catch (e) { error.value = e.message; } };
onMounted(load);
async function cancel(b) {
  error.value = ok.value = '';
  if (!confirm('Отменить запись?')) return;
  try { await api(`/bookings/${b.id}/cancel`, { method: 'PATCH' }); ok.value = 'Запись отменена'; await load(); }
  catch (e) { error.value = e.message; }
}
const fmt = (d) => new Date(d).toLocaleString('ru-RU', { dateStyle: 'medium', timeStyle: 'short' });
const canCancel = (b) => b.status === 'confirmed' && new Date(b.group.startsAt) > new Date();
</script>
<template>
  <h2>Мои записи</h2>
  <Msg :error="error" :ok="ok" />
  <p v-if="!items.length" class="muted">Записей пока нет. <RouterLink to="/">Выбрать экскурсию</RouterLink></p>
  <div v-for="b in items" :key="b.id" class="card row between">
    <div>
      <b>{{ b.group.excursion.title }}</b>
      <div class="muted">{{ fmt(b.group.startsAt) }} · мест: {{ b.seats }} · {{ b.seats * b.pricePerSeat }} ₽</div>
    </div>
    <div class="row">
      <span class="badge" :class="b.status">{{ labels[b.status] }}</span>
      <button v-if="canCancel(b)" class="btn small danger" @click="cancel(b)">Отменить</button>
    </div>
  </div>
</template>
