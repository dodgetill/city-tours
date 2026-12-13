import { createRouter, createWebHistory } from 'vue-router';
import { auth } from './api.js';
import CatalogView from './views/CatalogView.vue';
import ExcursionView from './views/ExcursionView.vue';
import LoginView from './views/LoginView.vue';
import RegisterView from './views/RegisterView.vue';
import MyBookingsView from './views/MyBookingsView.vue';
import GuideView from './views/GuideView.vue';
import AdminView from './views/AdminView.vue';

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', component: CatalogView },
    { path: '/excursions/:id', component: ExcursionView },
    { path: '/login', component: LoginView },
    { path: '/register', component: RegisterView },
    { path: '/my', component: MyBookingsView, meta: { role: 'tourist' } },
    { path: '/guide', component: GuideView, meta: { role: 'guide' } },
    { path: '/admin', component: AdminView, meta: { role: 'admin' } },
    { path: '/:pathMatch(.*)*', redirect: '/' },
  ],
});

// Защита страниц по роли (настоящая проверка всё равно на сервере)
router.beforeEach((to) => {
  const role = to.meta.role;
  if (!role) return true;
  if (!auth.user) return { path: '/login', query: { next: to.fullPath } };
  if (auth.user.role !== role) return '/';
  return true;
});

export default router;
