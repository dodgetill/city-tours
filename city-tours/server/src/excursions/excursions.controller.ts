import {
  Controller,
  Get,
  NotFoundException,
  Param,
  ParseIntPipe,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { ApiTags } from '@nestjs/swagger';
import { Repository } from 'typeorm';
import { Excursion } from '../entities/excursion.entity.js';
import { Category } from '../entities/category.entity.js';
import { ImagesService } from './images.service.js';

// Публичные данные для каталога и страницы экскурсии
@ApiTags('Каталог')
@Controller()
export class ExcursionsController {
  constructor(
    @InjectRepository(Excursion)
    private readonly excursions: Repository<Excursion>,
    @InjectRepository(Category)
    private readonly categories: Repository<Category>,
    private readonly images: ImagesService,
  ) {}

  @Get('categories')
  findCategories() {
    return this.categories.find({ order: { name: 'ASC' } });
  }

  @Get('excursions/:id')
  async findOne(@Param('id', ParseIntPipe) id: number) {
    const excursion = await this.excursions.findOne({
      where: { id, isActive: true },
      relations: { category: true },
    });
    if (!excursion) throw new NotFoundException('Экскурсия не найдена');
    return Object.assign(excursion, { images: await this.images.listFor(id) });
  }
}
