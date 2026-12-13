import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import { Booking } from '../entities/booking.entity.js';
import { TourGroup } from '../entities/tour-group.entity.js';

@Injectable()
export class GuideService {
  constructor(@InjectDataSource() private readonly dataSource: DataSource) {}

  // Только группы текущего гида, с участниками (без отменённых записей)
  async myGroups(guideId: number) {
    const groups = await this.dataSource.getRepository(TourGroup).find({
      where: { guideId },
      relations: { excursion: true, bookings: { user: true } },
      order: { startsAt: 'DESC' },
    });
    return groups.map((g) => {
      const active = g.bookings.filter((b) => b.status !== 'cancelled');
      return {
        id: g.id,
        title: g.excursion.title,
        meetingPoint: g.excursion.meetingPoint,
        durationMin: g.excursion.durationMin,
        startsAt: g.startsAt,
        capacity: g.capacity,
        status: g.status,
        taken: active.reduce((sum, b) => sum + b.seats, 0),
        participants: active.map((b) => ({
          bookingId: b.id,
          fullName: b.user.fullName,
          phone: b.user.phone,
          seats: b.seats,
          status: b.status,
        })),
      };
    });
  }

  // После начала экскурсии гид закрывает группу: подтверждённые записи становятся «посещёнными»
  async complete(groupId: number, guideId: number) {
    return this.dataSource.transaction('READ COMMITTED', async (manager) => {
      const group = await manager.findOne(TourGroup, {
        where: { id: groupId, guideId },
        lock: { mode: 'pessimistic_write' },
      });
      if (!group) throw new NotFoundException('Группа не найдена'); // чужие группы не раскрываем
      if (group.status !== 'scheduled')
        throw new ConflictException('Группа уже закрыта или отменена');
      if (group.startsAt > new Date())
        throw new ConflictException('Экскурсия ещё не началась');
      group.status = 'completed';
      await manager.save(group);
      const res = await manager.update(
        Booking,
        { groupId, status: 'confirmed' },
        { status: 'attended' },
      );
      return { id: groupId, status: group.status, attended: res.affected ?? 0 };
    });
  }
}
