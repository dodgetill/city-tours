import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { TourGroup } from '../entities/tour-group.entity.js';
import { Excursion } from '../entities/excursion.entity.js';
import { Category } from '../entities/category.entity.js';
import { GroupsController } from './groups.controller.js';
import { GroupsService } from './groups.service.js';

@Module({
  imports: [TypeOrmModule.forFeature([TourGroup, Excursion, Category])],
  controllers: [GroupsController],
  providers: [GroupsService],
})
export class GroupsModule {}
