import { SetMetadata } from '@nestjs/common';
import type { UserRole } from '../entities/user.entity.js';

export const ROLES_KEY = 'roles';
// Пример: @Roles('admin') или @Roles('tourist', 'admin')
export const Roles = (...roles: UserRole[]) => SetMetadata(ROLES_KEY, roles);
