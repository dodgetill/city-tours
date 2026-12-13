import {
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectDataSource, InjectRepository } from '@nestjs/typeorm';
import { DataSource, Repository } from 'typeorm';
import { Booking } from '../entities/booking.entity.js';
import { TourGroup } from '../entities/tour-group.entity.js';
import { CreateBookingDto } from './dto/create-booking.dto.js';

@Injectable()
export class BookingsService {
  constructor(
    @InjectDataSource() private readonly dataSource: DataSource,
    @InjectRepository(Booking) private readonly bookings: Repository<Booking>,
  ) {}

  // Запись на экскурсию с ограничением мест (ключевая функция проекта)
  async create(userId: number, dto: CreateBookingDto) {
    return this.dataSource.transaction('READ COMMITTED', async (manager) => {
      // 1. Блокируем строку группы (SELECT ... FOR UPDATE): остальные записи в эту группу ждут
      const group = await manager.findOne(TourGroup, {
        where: { id: dto.groupId },
        relations: { excursion: true },
        lock: { mode: 'pessimistic_write' },
      });
      if (!group) throw new NotFoundException('Группа не найдена');
      if (group.status !== 'scheduled')
        throw new ConflictException('Запись в эту группу закрыта');
      if (group.startsAt <= new Date())
        throw new ConflictException('Экскурсия уже началась или прошла');

      // 2. Турист уже записан в эту группу?
      const already = await manager
        .createQueryBuilder(Booking, 'b')
        .where('b.groupId = :g AND b.userId = :u', {
          g: dto.groupId,
          u: userId,
        })
        .andWhere("b.status <> 'cancelled'")
        .getCount();
      if (already > 0)
        throw new ConflictException('Вы уже записаны в эту группу');

      // 3. Считаем занятые места
      const raw = await manager
        .createQueryBuilder(Booking, 'b')
        .select('COALESCE(SUM(b.seats), 0)', 'taken')
        .where('b.groupId = :g', { g: dto.groupId })
        .andWhere("b.status <> 'cancelled'")
        .getRawOne<{ taken: string }>();
      const taken = Number(raw?.taken ?? 0);
      const free = group.capacity - taken;

      // 4. Проверяем лимит
      if (dto.seats > free) {
        throw new ConflictException(
          free === 0
            ? 'В группе нет свободных мест'
            : `Недостаточно мест: свободно ${free}, запрошено ${dto.seats}`,
        );
      }

      // 5. Сохраняем запись. Цену копируем из экскурсии.
      return manager.save(
        manager.create(Booking, {
          groupId: dto.groupId,
          userId,
          seats: dto.seats,
          pricePerSeat: group.excursion.price,
          status: 'confirmed',
        }),
      );
    });
  }

  findByUser(userId: number) {
    return this.bookings.find({
      where: { userId },
      relations: { group: { excursion: true } },
      order: { createdAt: 'DESC' },
    });
  }

  async cancel(id: number, userId: number) {
    return this.dataSource.transaction('READ COMMITTED', async (manager) => {
      const booking = await manager.findOne(Booking, {
        where: { id },
        lock: { mode: 'pessimistic_write' },
      });
      if (!booking) throw new NotFoundException('Запись не найдена');
      if (booking.userId !== userId)
        throw new ForbiddenException('Это не ваша запись');
      if (booking.status !== 'confirmed')
        throw new ConflictException('Эту запись нельзя отменить');

      const group = await manager.findOneByOrFail(TourGroup, {
        id: booking.groupId,
      });
      if (group.startsAt <= new Date())
        throw new ConflictException(
          'Экскурсия уже началась, отмена невозможна',
        );

      booking.status = 'cancelled';
      return manager.save(booking);
    });
  }
}
