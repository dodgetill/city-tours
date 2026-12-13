<script setup>
import { ref, onMounted } from 'vue';
import { api } from '../api.js';
import Msg from '../components/Msg.vue';

const groups = ref([]), error = ref(''), ok = ref('');
const statusLabel = { scheduled: 'запланирована', cancelled: 'отменена', completed: 'проведена' };
const load = async () => { try { groups.value = await api('/guide/groups'); } catch (e) { error.value = e.message; } };
onMounted(load);
const fmt = (d) => new Date(d).toLocaleString('ru-RU', { dateStyle: 'medium', timeStyle: 'short' });
// закрыть группу можно только после начала экскурсии
const canComplete = (g) => g.status === 'scheduled' && new Date(g.startsAt) <= new Date();
async function complete(g) {
  error.value = ok.value = '';
  if (!confirm('Отметить группу проведённой? Все записи станут «посещёнными».')) return;
  try { await api(`/guide/groups/${g.id}/complete`, { method: 'PATCH' }); ok.value = 'Группа закрыта'; await load(); }
  catch (e) { error.value = e.message; }
}
</script>

<template>
  <h2>Мои экскурсии</h2>
  <Msg :error="error" :ok="ok" />
  <p v-if="!groups.length" class="muted">Вам пока не назначены группы</p>
  <div v-for="g in groups" :key="g.id" class="card">
    <div class="row between">
      <div>
        <b>{{ g.title }}</b>
        <div class="muted">{{ fmt(g.startsAt) }} · {{ g.durationMin }} мин · сбор: {{ g.meetingPoint }}</div>
        <div class="muted">занято {{ g.taken }} из {{ g.capacity }}</div>
      </div>
      <div class="row">
        <span class="badge" :class="g.status === 'cancelled' ? 'cancelled' : g.status === 'completed' ? 'attended' : ''">{{ statusLabel[g.status] }}</span>
        <button v-if="canComplete(g)" class="btn small" @click="complete(g)">Группа проведена</button>
      </div>
    </div>
    <ul v-if="g.participants.length" class="muted">
      <li v-for="p in g.participants" :key="p.bookingId">{{ p.fullName }} · мест: {{ p.seats }}<span v-if="p.phone"> · {{ p.phone }}</span><span v-if="p.status === 'attended'"> · был(а)</span></li>
    </ul>
    <p v-else class="muted">Участников нет</p>
  </div>
</template>
