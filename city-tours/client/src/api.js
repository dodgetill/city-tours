import { reactive } from 'vue';

export const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:3000';

// Состояние авторизации: токен и пользователь хранятся в localStorage
export const auth = reactive({
  token: localStorage.getItem('token'),
  user: JSON.parse(localStorage.getItem('user') || 'null'),
});

export function setAuth(data) {
  auth.token = data?.accessToken ?? null;
  auth.user = data?.user ?? null;
  if (data) {
    localStorage.setItem('token', data.accessToken);
    localStorage.setItem('user', JSON.stringify(data.user));
  } else {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
  }
}

export const fileUrl = (path) => (path ? API_URL + path : '');

// Единая обёртка над fetch: подставляет токен, разбирает ошибки сервера
export async function api(path, { method = 'GET', body, form } = {}) {
  const headers = {};
  if (auth.token) headers.Authorization = `Bearer ${auth.token}`;
  let payload;
  if (form) payload = form; // multipart: Content-Type проставит браузер
  else if (body !== undefined) {
    headers['Content-Type'] = 'application/json';
    payload = JSON.stringify(body);
  }
  const res = await fetch(API_URL + path, { method, headers, body: payload });
  const data = await res.json().catch(() => null);
  if (!res.ok) {
    if (res.status === 401 && auth.token) setAuth(null); // токен истёк
    const msg = Array.isArray(data?.message) ? data.message.join('; ') : data?.message;
    throw new Error(msg || `Ошибка ${res.status}`);
  }
  return data;
}
