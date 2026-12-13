<script setup>
import { reactive, ref, onMounted } from 'vue';
import { api, fileUrl } from '../api.js';
import Msg from '../components/Msg.vue';

const tab = ref('guides');
const guides = ref([]), categories = ref([]), excursions = ref([]), groups = ref([]);
const error = ref(''), ok = ref('');

const guideForm = reactive({ fullName: '', email: '', password: '', phone: '', experienceYears: 0, bio: '' });
const emptyEx = () => ({ categoryId: '', title: '', description: '', durationMin: 90, price: 800, meetingPoint: '' });
const exForm = reactive(emptyEx());
const editingEx = ref(null); // id редактируемой экскурсии
const emptyGr = () => ({ excursionId: '', guideId: '', startsAt: '', capacity: 10 });
const grForm = reactive(emptyGr());
const editingGr = ref(null);
const photoEx = ref(''), photoFile = ref(null), photos = ref([]);
const catName = ref('');
const MAX_PHOTO = 5 * 1024 * 1024;
const PHOTO_TYPES = ['image/jpeg', 'image/png', 'image/webp'];

async function loadAll() {
  [guides.value, categories.value, excursions.value, groups.value] = await Promise.all([
    api('/admin/guides'), api('/admin/categories'), api('/admin/excursions'), api('/admin/groups'),
  ]);
}
onMounted(() => loadAll().catch((e) => (error.value = e.message)));

// общий обработчик: сброс сообщений, вызов, показ результата, перезагрузка данных
async function run(fn, success) {
  error.value = ok.value = '';
  try { await fn(); ok.value = success; await loadAll(); return true; } catch (e) { error.value = e.message; return false; }
}
const clean = (o) => Object.fromEntries(Object.entries(o).filter(([, v]) => v !== '' && v !== null));
const fmt = (d) => new Date(d).toLocaleString('ru-RU', { dateStyle: 'medium', timeStyle: 'short' });
// ISO с сервера -> значение для <input type="datetime-local"> в местном времени
const toLocalInput = (iso) => { const d = new Date(iso); return new Date(d - d.getTimezoneOffset() * 60000).toISOString().slice(0, 16); };
const statusLabel = { scheduled: 'запланирована', cancelled: 'отменена', completed: 'проведена' };

// ----- гиды
const createGuide = () => run(() => api('/admin/guides', { method: 'POST', body: clean({ ...guideForm, experienceYears: Number(guideForm.experienceYears) }) }), 'Гид создан');

const deleteGuide = async (g) => {
  if (!confirm(`Удалить гида «${g.user.fullName}»? Это возможно, только если у него нет групп.`)) return;
  await run(() => api(`/admin/guides/${g.userId}`, { method: 'DELETE' }), 'Гид удалён');
};

// ----- категории
const createCategory = async () => {
  if (await run(() => api('/admin/categories', { method: 'POST', body: { name: catName.value } }), 'Категория создана')) catName.value = '';
};
async function renameCategory(c) {
  const name = prompt('Новое название категории', c.name)?.trim();
  if (!name || name === c.name) return;
  await run(() => api(`/admin/categories/${c.id}`, { method: 'PATCH', body: { name } }), 'Категория переименована');
}
const deleteCategory = async (c) => {
  if (!confirm(`Удалить категорию «${c.name}»? Это возможно, только если в ней нет экскурсий.`)) return;
  await run(() => api(`/admin/categories/${c.id}`, { method: 'DELETE' }), 'Категория удалена');
};

// ----- экскурсии
async function deleteExcursion(e) {
  if (!confirm(`Удалить экскурсию «${e.title}»? Если у неё есть группы, она будет только скрыта из каталога.`)) return;
  error.value = ok.value = '';
  try {
    const r = await api(`/admin/excursions/${e.id}`, { method: 'DELETE' });
    ok.value = r.result === 'deleted' ? 'Экскурсия удалена' : 'У экскурсии есть группы: она скрыта из каталога, но не удалена';
    await loadAll();
  } catch (err) { error.value = err.message; }
}
function editExcursion(e) {
  editingEx.value = e.id;
  Object.assign(exForm, { categoryId: e.categoryId, title: e.title, description: e.description, durationMin: e.durationMin, price: e.price, meetingPoint: e.meetingPoint });
}
function resetEx() { editingEx.value = null; Object.assign(exForm, emptyEx()); }
async function saveExcursion() {
  const body = { ...exForm, categoryId: Number(exForm.categoryId), durationMin: Number(exForm.durationMin), price: Number(exForm.price) };
  const id = editingEx.value;
  const done = await run(() => api(id ? `/admin/excursions/${id}` : '/admin/excursions', { method: id ? 'PATCH' : 'POST', body }), id ? 'Экскурсия обновлена' : 'Экскурсия создана');
  if (done) resetEx();
}
const toggleActive = (e) => run(() => api(`/admin/excursions/${e.id}`, { method: 'PATCH', body: { isActive: !e.isActive } }), e.isActive ? 'Экскурсия скрыта из каталога' : 'Экскурсия снова в каталоге');

// ----- группы
function editGroup(g) {
  editingGr.value = g.id;
  Object.assign(grForm, { excursionId: g.excursionId, guideId: g.guideId, startsAt: toLocalInput(g.startsAt), capacity: g.capacity });
}
function resetGr() { editingGr.value = null; Object.assign(grForm, emptyGr()); }
async function saveGroup() {
  const startsAt = new Date(grForm.startsAt).toISOString();
  const id = editingGr.value;
  const body = id
    ? { guideId: Number(grForm.guideId), startsAt, capacity: Number(grForm.capacity) }
    : { excursionId: Number(grForm.excursionId), guideId: Number(grForm.guideId), startsAt, capacity: Number(grForm.capacity) };
  const done = await run(() => api(id ? `/admin/groups/${id}` : '/admin/groups', { method: id ? 'PATCH' : 'POST', body }), id ? 'Группа обновлена' : 'Группа создана');
  if (done) resetGr();
}
async function deleteGroup(g) {
  if (!confirm('Удалить группу? Это возможно, только если в ней не было записей.')) return;
  await run(() => api(`/admin/groups/${g.id}`, { method: 'DELETE' }), 'Группа удалена');
}
async function cancelGroup(g) {
  const msg = g.taken ? `Отменить группу? Записи участников (мест: ${g.taken}) тоже будут отменены.` : 'Отменить группу?';
  if (!confirm(msg)) return;
  await run(() => api(`/admin/groups/${g.id}/cancel`, { method: 'PATCH' }), 'Группа отменена');
}

// ----- фото
async function loadPhotos() { photos.value = photoEx.value ? await api(`/admin/excursions/${photoEx.value}/images`).catch(() => []) : []; }
async function upload() {
  if (!photoFile.value) return (error.value = 'Выберите файл');
  // быстрая проверка на клиенте; настоящая (по содержимому файла) выполняется на сервере
  if (!PHOTO_TYPES.includes(photoFile.value.type)) return (error.value = 'Допустимы только JPEG, PNG и WebP');
  if (photoFile.value.size > MAX_PHOTO) return (error.value = 'Файл больше 5 МБ');
  const form = new FormData();
  form.append('file', photoFile.value);
  await run(() => api(`/admin/excursions/${photoEx.value}/images`, { method: 'POST', form }), 'Фото загружено');
  await loadPhotos();
}
async function removePhoto(id) {
  await run(() => api(`/admin/images/${id}`, { method: 'DELETE' }), 'Фото удалено');
  await loadPhotos();
}
</script>

<template>
  <h2>Администрирование</h2>
  <div class="tabs">
    <button v-for="[k, t] in [['guides', 'Гиды'], ['excursions', 'Экскурсии'], ['groups', 'Группы'], ['categories', 'Категории'], ['photos', 'Фото']]" :key="k"
      class="btn small" :class="{ ghost: tab !== k }" @click="tab = k; error = ok = ''">{{ t }}</button>
  </div>
  <Msg :error="error" :ok="ok" />

  <section v-if="tab === 'guides'">
    <form class="card" @submit.prevent="createGuide">
      <h3>Новый гид</h3>
      <label>ФИО</label><input v-model.trim="guideForm.fullName" required minlength="2" />
      <label>Email</label><input v-model.trim="guideForm.email" type="email" required />
      <label>Пароль (от 8 символов)</label><input v-model="guideForm.password" type="password" required minlength="8" />
      <label>Телефон</label><input v-model.trim="guideForm.phone" placeholder="+79001234567" />
      <label>Опыт, лет</label><input v-model="guideForm.experienceYears" type="number" min="0" max="255" />
      <label>О гиде</label><textarea v-model.trim="guideForm.bio" rows="2"></textarea>
      <p><button class="btn">Создать</button></p>
    </form>
    <div v-for="g in guides" :key="g.userId" class="card row between">
      <span><b>{{ g.user.fullName }}</b> <span class="muted">{{ g.user.email }} · опыт {{ g.experienceYears }} л.</span></span>
      <button class="btn small danger" @click="deleteGuide(g)">Удалить</button>
    </div>
  </section>

  <section v-if="tab === 'excursions'">
    <form class="card" @submit.prevent="saveExcursion">
      <h3>{{ editingEx ? 'Редактирование экскурсии' : 'Новая экскурсия' }}</h3>
      <label>Категория</label>
      <select v-model="exForm.categoryId" required><option value="" disabled>Выберите</option><option v-for="c in categories" :key="c.id" :value="c.id">{{ c.name }}</option></select>
      <label>Название</label><input v-model.trim="exForm.title" required minlength="2" />
      <label>Описание</label><textarea v-model.trim="exForm.description" rows="3" required minlength="5"></textarea>
      <div class="row">
        <div><label>Длительность, мин</label><input v-model="exForm.durationMin" type="number" min="1" required /></div>
        <div><label>Цена, ₽</label><input v-model="exForm.price" type="number" min="0" step="0.01" required /></div>
      </div>
      <label>Место сбора</label><input v-model.trim="exForm.meetingPoint" required minlength="2" />
      <p class="row"><button class="btn">{{ editingEx ? 'Сохранить' : 'Создать' }}</button><button v-if="editingEx" type="button" class="btn ghost" @click="resetEx">Отмена</button></p>
    </form>
    <div v-for="e in excursions" :key="e.id" class="card row between">
      <span>{{ e.title }} <span class="muted">· {{ e.category?.name }} · {{ e.price }} ₽ · {{ e.durationMin }} мин</span></span>
      <span class="row">
        <span v-if="!e.isActive" class="badge cancelled">скрыта</span>
        <button class="btn small ghost" @click="editExcursion(e)">Изменить</button>
        <button class="btn small ghost" @click="toggleActive(e)">{{ e.isActive ? 'Скрыть' : 'Показать' }}</button>
        <button class="btn small danger" @click="deleteExcursion(e)">Удалить</button>
      </span>
    </div>
  </section>

  <section v-if="tab === 'groups'">
    <form class="card" @submit.prevent="saveGroup">
      <h3>{{ editingGr ? 'Редактирование группы' : 'Новая группа' }}</h3>
      <label>Экскурсия</label>
      <select v-model="grForm.excursionId" required :disabled="!!editingGr"><option value="" disabled>Выберите</option><option v-for="e in excursions.filter((x) => x.isActive || x.id === grForm.excursionId)" :key="e.id" :value="e.id">{{ e.title }}</option></select>
      <label>Гид</label>
      <select v-model="grForm.guideId" required><option value="" disabled>Выберите</option><option v-for="g in guides" :key="g.userId" :value="g.userId">{{ g.user.fullName }}</option></select>
      <label>Дата и время начала</label><input v-model="grForm.startsAt" type="datetime-local" required />
      <label>Мест в группе</label><input v-model="grForm.capacity" type="number" min="1" required />
      <p class="row"><button class="btn">{{ editingGr ? 'Сохранить' : 'Создать' }}</button><button v-if="editingGr" type="button" class="btn ghost" @click="resetGr">Отмена</button></p>
    </form>
    <div v-for="g in groups" :key="g.id" class="card row between">
      <div>
        <b>{{ g.title }}</b>
        <div class="muted">{{ fmt(g.startsAt) }} · гид: {{ g.guideName }} · занято {{ g.taken }} из {{ g.capacity }}</div>
      </div>
      <div class="row">
        <span class="badge" :class="g.status === 'cancelled' ? 'cancelled' : g.status === 'completed' ? 'attended' : ''">{{ statusLabel[g.status] }}</span>
        <template v-if="g.status === 'scheduled' && new Date(g.startsAt) > new Date()">
          <button class="btn small ghost" @click="editGroup(g)">Изменить</button>
          <button class="btn small danger" @click="cancelGroup(g)">Отменить</button>
        </template>
        <button class="btn small ghost" @click="deleteGroup(g)">Удалить</button>
      </div>
    </div>
  </section>

  <section v-if="tab === 'categories'">
    <form class="card" @submit.prevent="createCategory">
      <h3>Новая категория</h3>
      <label>Название</label><input v-model.trim="catName" required minlength="2" maxlength="100" />
      <p><button class="btn">Создать</button></p>
    </form>
    <div v-for="c in categories" :key="c.id" class="card row between">
      <span>{{ c.name }}</span>
      <span class="row">
        <button class="btn small ghost" @click="renameCategory(c)">Переименовать</button>
        <button class="btn small danger" @click="deleteCategory(c)">Удалить</button>
      </span>
    </div>
  </section>

  <section v-if="tab === 'photos'">
    <div class="card">
      <h3>Фото экскурсии</h3>
      <label>Экскурсия</label>
      <select v-model="photoEx" @change="loadPhotos"><option value="" disabled>Выберите</option><option v-for="e in excursions" :key="e.id" :value="e.id">{{ e.title }}{{ e.isActive ? '' : ' (скрыта)' }}</option></select>
      <template v-if="photoEx">
        <label>Файл (JPEG, PNG, WebP, до 5 МБ)</label>
        <input type="file" accept="image/jpeg,image/png,image/webp" @change="photoFile = $event.target.files[0]" />
        <p><button class="btn" @click="upload">Загрузить</button></p>
        <p v-if="!photos.length" class="muted">Фотографий пока нет</p>
        <div class="gallery">
          <div v-for="p in photos" :key="p.id">
            <img :src="fileUrl(p.url)" alt="" /><br />
            <button class="btn small danger" @click="removePhoto(p.id)">Удалить</button>
          </div>
        </div>
      </template>
    </div>
  </section>
</template>
