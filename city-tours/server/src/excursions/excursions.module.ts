import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Excursion } from '../entities/excursion.entity.js';
import { ExcursionImage } from '../entities/excursion-image.entity.js';
import { Category } from '../entities/category.entity.js';
import { ExcursionsController } from './excursions.controller.js';
import { ImagesService } from './images.service.js';

@Module({
  imports: [TypeOrmModule.forFeature([Excursion, ExcursionImage, Category])],
  controllers: [ExcursionsController],
  providers: [ImagesService],
  exports: [ImagesService],
})
export class ExcursionsModule {}
