import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { TourGroup } from '../entities/tour-group.entity.js';
import { QueryGroupsDto } from './dto/query-groups.dto.js';

@Injectable()
export class GroupsService {
  constructor(
    @InjectRepository(TourGroup) private readonly groups: Repository<TourGroup>,
  ) {}

  async findAll(q: QueryGroupsDto) {
    // Общие условия: будущие, не отменённые группы активных экскурсий
    const base = this.groups
      .createQueryBuilder('g')
      .innerJoin('g.excursion', 'e')
      .innerJoin('e.category', 'c')
      .where("g.status = 'scheduled'")
      .andWhere('g.startsAt > NOW()')
      .andWhere('e.isActive = true');

    if (q.search)
      base.andWhere('e.title LIKE :search', { search: `%${q.search}%` });
    if (q.excursionId)
      base.andWhere('e.id = :excursionId', { excursionId: q.excursionId });
    if (q.categoryId)
      base.andWhere('e.categoryId = :categoryId', { categoryId: q.categoryId });
    if (q.dateFrom)
      base.andWhere('g.startsAt >= :dateFrom', { dateFrom: q.dateFrom });
    if (q.dateTo)
      base.andWhere('g.startsAt < DATE_ADD(:dateTo, INTERVAL 1 DAY)', {
        dateTo: q.dateTo,
      });

    const total = await base.clone().getCount();

    const items = await base
      .clone()
      .leftJoin('g.bookings', 'b', "b.status <> 'cancelled'")
      .select('g.id', 'id')
      .addSelect('e.id', 'excursionId')
      .addSelect('e.title', 'title')
      .addSelect('c.name', 'category')
      .addSelect('e.price', 'price')
      .addSelect('g.startsAt', 'startsAt')
      .addSelect('g.capacity', 'capacity')
      .addSelect('g.capacity - COALESCE(SUM(b.seats), 0)', 'freeSeats')
      .groupBy('g.id')
      .addGroupBy('e.id')
      .addGroupBy('e.title')
      .addGroupBy('c.name')
      .addGroupBy('e.price')
      .addGroupBy('g.startsAt')
      .addGroupBy('g.capacity')
      .orderBy('g.startsAt', 'ASC')
      .offset((q.page - 1) * q.limit)
      .limit(q.limit)
      .getRawMany();

    return {
      items: items.map((r) => ({
        ...r,
        excursionId: Number(r.excursionId),
        price: Number(r.price),
        capacity: Number(r.capacity),
        freeSeats: Number(r.freeSeats),
      })),
      total,
      page: q.page,
      pages: Math.ceil(total / q.limit),
    };
  }
}
