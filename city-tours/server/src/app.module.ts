import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { GroupsModule } from './groups/groups.module.js';
import { BookingsModule } from './bookings/bookings.module.js';
import { AuthModule } from './auth/auth.module.js';
import { UsersModule } from './users/users.module.js';
import { AdminModule } from './admin/admin.module.js';
import { ExcursionsModule } from './excursions/excursions.module.js';
import { GuideModule } from './guide/guide.module.js';
import { entities } from './entities/index.js';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    TypeOrmModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        type: 'mysql' as const,
        host: config.get<string>('DB_HOST'),
        port: Number(config.get('DB_PORT')),
        username: config.get<string>('DB_USER'),
        password: config.get<string>('DB_PASSWORD'),
        database: config.get<string>('DB_NAME'),
        charset: 'utf8mb4',
        entities,
        synchronize: false, // схему создаёт наш SQL-скрипт, а не TypeORM
      }),
    }),
    AuthModule,
    UsersModule,
    AdminModule,
    GuideModule,
    ExcursionsModule,
    GroupsModule,
    BookingsModule,
  ],
})
export class AppModule {}
