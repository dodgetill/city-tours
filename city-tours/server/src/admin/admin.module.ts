import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { User } from '../entities/user.entity.js';
import { GuideProfile } from '../entities/guide-profile.entity.js';
import { Category } from '../entities/category.entity.js';
import { Excursion } from '../entities/excursion.entity.js';
import { TourGroup } from '../entities/tour-group.entity.js';
import { ExcursionsModule } from '../excursions/excursions.module.js';
import { AdminController } from './admin.controller.js';
import { AdminService } from './admin.service.js';

@Module({
  imports: [
    ExcursionsModule,
    TypeOrmModule.forFeature([
      User,
      GuideProfile,
      Category,
      Excursion,
      TourGroup,
    ]),
  ],
  controllers: [AdminController],
  providers: [AdminService],
})
export class AdminModule {}
