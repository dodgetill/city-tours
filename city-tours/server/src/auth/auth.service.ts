import {
  ConflictException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InjectRepository } from '@nestjs/typeorm';
import { compare, hash } from 'bcryptjs';
import { Repository } from 'typeorm';
import { User } from '../entities/user.entity.js';
import { LoginDto } from './dto/login.dto.js';
import { RegisterDto } from './dto/register.dto.js';

@Injectable()
export class AuthService {
  constructor(
    @InjectRepository(User) private readonly users: Repository<User>,
    private readonly jwt: JwtService,
  ) {}

  async register(dto: RegisterDto) {
    const email = dto.email.trim().toLowerCase();
    if (await this.users.existsBy({ email })) {
      throw new ConflictException('Пользователь с таким email уже существует');
    }
    const user = this.users.create({
      email,
      passwordHash: await hash(dto.password, 10),
      fullName: dto.fullName.trim(),
      phone: dto.phone ?? null,
      role: 'tourist', // через регистрацию можно стать только туристом
    });
    try {
      await this.users.save(user);
    } catch (e) {
      // два одновременных запроса с одним email: уникальный индекс в базе не пропустит второй
      if ((e as { code?: string }).code === 'ER_DUP_ENTRY') {
        throw new ConflictException(
          'Пользователь с таким email уже существует',
        );
      }
      throw e;
    }
    return this.buildResponse(user);
  }

  async login(dto: LoginDto) {
    const user = await this.users
      .createQueryBuilder('u')
      .addSelect('u.passwordHash') // по умолчанию хеш не выбирается
      .where('u.email = :email', { email: dto.email.trim().toLowerCase() })
      .getOne();
    // Одно и то же сообщение для неверного email и пароля: так не подсказываем, какие email зарегистрированы
    if (!user || !(await compare(dto.password, user.passwordHash))) {
      throw new UnauthorizedException('Неверный email или пароль');
    }
    return this.buildResponse(user);
  }

  me(id: number) {
    return this.users.findOneByOrFail({ id });
  }

  private async buildResponse(user: User) {
    const accessToken = await this.jwt.signAsync({
      sub: user.id,
      role: user.role,
    });
    return {
      accessToken,
      user: {
        id: user.id,
        email: user.email,
        fullName: user.fullName,
        role: user.role,
      },
    };
  }
}
