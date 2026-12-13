import type { UserRole } from '../entities/user.entity.js';

// Что хранится внутри токена и что попадает в request.user
export interface AuthUser {
  id: number;
  role: UserRole;
}
