import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import type { AuthUser } from './auth.types.js';

// Проверяет заголовок Authorization: Bearer <токен>.
// Если токен верный, кладёт id и роль в request.user.
@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(private readonly jwt: JwtService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    const header: string | undefined = request.headers['authorization'];
    const [type, token] = header?.split(' ') ?? [];
    if (type !== 'Bearer' || !token) {
      throw new UnauthorizedException(
        'Требуется вход: передайте токен в заголовке Authorization',
      );
    }
    try {
      const payload = await this.jwt.verifyAsync<{
        sub: number;
        role: AuthUser['role'];
      }>(token);
      request.user = { id: payload.sub, role: payload.role } satisfies AuthUser;
      return true;
    } catch {
      throw new UnauthorizedException(
        'Токен недействителен или истёк, войдите заново',
      );
    }
  }
}
