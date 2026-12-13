import {
  ConflictException,
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { InjectDataSource, InjectRepository } from '@nestjs/typeorm';
import { hash } from 'bcryptjs';
import { DataSource, Repository } from 'typeorm';
import { User } from '../entities/user.entity.js';
import { GuideProfile } from '../entities/guide-profile.entity.js';
import { Category } from '../entities/category.entity.js';
import { Excursion } from '../entities/excursion.entity.js';
import { TourGroup } from '../entities/tour-group.entity.js';
import { CreateGuideDto } from './dto/create-guide.dto.js';
import { CreateExcursionDto } from './dto/create-excursion.dto.js';
import { CreateGroupDto } from './dto/create-group.dto.js';
import { UpdateExcursionDto } from './dto/update-excursion.dto.js';
import { UpdateGroupDto } from './dto/update-group.dto.js';
import { ImagesService } from '../excursions/images.service.js';
import { Booking } from '../entities/booking.entity.js';
import { CategoryDto } from './dto/category.dto.js';

@Injectable()
export class AdminService {
  constructor(
    @InjectDataSource() private readonly dataSource: DataSource,
    @InjectRepository(User) private readonly users: Repository<User>,
    @InjectRepository(Category)
    private readonly categories: Repository<Category>,
    @InjectRepository(Excursion)
    private readonly excursions: Repository<Excursion>,
    @InjectRepository(TourGroup) private readonly groups: Repository<TourGroup>,
    private readonly images: ImagesService,
  ) {}

  async createGuide(dto: CreateGuideDto) {
    const email = dto.email.trim().toLowerCase();
    if (await this.users.existsBy({ email }))
      throw new ConflictException('Пользователь с таким email уже существует');

    try {
      return await this.dataSource.transaction(async (manager) => {
        const user = await manager.save(
          User,
          manager.create(User, {
            email,
            passwordHash: await hash(dto.password, 10),
            fullName: dto.fullName.trim(),
            phone: dto.phone ?? null,
            role: 'guide',
          }),
        );
        await manager.save(
          GuideProfile,
          manager.create(GuideProfile, {
            userId: user.id,
            bio: dto.bio?.trim() || null,
            experienceYears: dto.experienceYears ?? 0,
          }),
        );
        return {
          id: user.id,
          email: user.email,
          fullName: user.fullName,
          phone: user.phone,
          role: user.role,
          guideProfile: {
            bio: dto.bio?.trim() || null,
            experienceYears: dto.experienceYears ?? 0,
          },
        };
      });
    } catch (e) {
      if ((e as { code?: string }).code === 'ER_DUP_ENTRY')
        throw new ConflictException(
          'Пользователь с таким email уже существует',
        );
      throw e;
    }
  }

  async createExcursion(dto: CreateExcursionDto) {
    const category = await this.categories.findOneBy({ id: dto.categoryId });
    if (!category) throw new NotFoundException('Категория не найдена');
    const excursion = this.excursions.create({
      categoryId: dto.categoryId,
      title: dto.title.trim(),
      description: dto.description.trim(),
      durationMin: dto.durationMin,
      price: dto.price,
      meetingPoint: dto.meetingPoint.trim(),
      isActive: dto.isActive ?? true,
    });
    return this.excursions.save(excursion);
  }

  async createGroup(dto: CreateGroupDto) {
    const startsAt = new Date(dto.startsAt);
    if (Number.isNaN(startsAt.getTime()))
      throw new BadRequestException('Некорректная дата начала');
    if (startsAt <= new Date())
      throw new BadRequestException('Дата группы должна быть в будущем');

    const [excursion, guide] = await Promise.all([
      this.excursions.findOneBy({ id: dto.excursionId }),
      this.dataSource
        .getRepository(GuideProfile)
        .findOneBy({ userId: dto.guideId }),
    ]);
    if (!excursion) throw new NotFoundException('Экскурсия не найдена');
    if (!excursion.isActive)
      throw new ConflictException(
        'Нельзя создать группу для неактивной экскурсии',
      );
    if (!guide) throw new NotFoundException('Профиль гида не найден');

    try {
      return await this.groups.save(
        this.groups.create({
          excursionId: dto.excursionId,
          guideId: dto.guideId,
          startsAt,
          capacity: dto.capacity,
          status: 'scheduled',
        }),
      );
    } catch (error) {
      throw this.mapGroupError(error);
    }
  }

  // Триггер БД бросает SIGNAL 45000 (errno 1644); по тексту сообщения проверять нельзя:
  // из-за кодировки он приходит искажённым. Дубль (гид, время) ловит uq_guide_start.
  private mapGroupError(error: unknown) {
    const e = error as { code?: string; errno?: number; sqlState?: string };
    if (
      e.errno === 1644 ||
      e.sqlState === '45000' ||
      e.code === 'ER_SIGNAL_EXCEPTION' ||
      e.code === 'ER_DUP_ENTRY'
    ) {
      return new ConflictException('У гида уже есть экскурсия в это время');
    }
    return error;
  }

  async updateExcursion(id: number, dto: UpdateExcursionDto) {
    const excursion = await this.excursions.findOneBy({ id });
    if (!excursion) throw new NotFoundException('Экскурсия не найдена');
    if (
      dto.categoryId !== undefined &&
      !(await this.categories.existsBy({ id: dto.categoryId }))
    ) {
      throw new NotFoundException('Категория не найдена');
    }
    const durationChanged =
      dto.durationMin !== undefined && dto.durationMin !== excursion.durationMin;
    Object.assign(excursion, dto);
    if (dto.title !== undefined) excursion.title = dto.title.trim();
    if (dto.description !== undefined)
      excursion.description = dto.description.trim();
    if (dto.meetingPoint !== undefined)
      excursion.meetingPoint = dto.meetingPoint.trim();

    return this.dataSource.transaction(async (manager) => {
      const saved = await manager.save(excursion);
      if (durationChanged) {
        // Триггеры БД срабатывают только на изменение групп, поэтому новую длительность
        // проверяем здесь: у будущих групп этой экскурсии не должно появиться пересечений у гида.
        const [{ n }] = await manager.query(
          `SELECT COUNT(*) AS n
             FROM tour_groups a JOIN excursions ea ON ea.id = a.excursion_id
             JOIN tour_groups b ON b.guide_id = a.guide_id AND b.id <> a.id AND b.status <> 'cancelled'
             JOIN excursions eb ON eb.id = b.excursion_id
            WHERE a.excursion_id = ? AND a.status = 'scheduled'
              AND a.starts_at < DATE_ADD(b.starts_at, INTERVAL eb.duration_min MINUTE)
              AND b.starts_at < DATE_ADD(a.starts_at, INTERVAL ea.duration_min MINUTE)`,
          [id],
        );
        if (Number(n) > 0)
          throw new ConflictException(
            'С такой длительностью у гида пересекаются экскурсии: сначала измените расписание групп',
          );
      }
      return saved;
    });
  }

  // Все группы (и прошедшие, и отменённые) с гидом и числом занятых мест
  async listGroups() {
    const rows = await this.groups
      .createQueryBuilder('g')
      .innerJoin('g.excursion', 'e')
      .innerJoin('g.guide', 'gp')
      .innerJoin('gp.user', 'u')
      .leftJoin('g.bookings', 'b', "b.status <> 'cancelled'")
      .select('g.id', 'id')
      .addSelect('g.excursionId', 'excursionId')
      .addSelect('e.title', 'title')
      .addSelect('g.guideId', 'guideId')
      .addSelect('u.fullName', 'guideName')
      .addSelect('g.startsAt', 'startsAt')
      .addSelect('g.capacity', 'capacity')
      .addSelect('g.status', 'status')
      .addSelect('COALESCE(SUM(b.seats), 0)', 'taken')
      .groupBy('g.id')
      .addGroupBy('e.title')
      .addGroupBy('u.fullName')
      .orderBy('g.startsAt', 'DESC')
      .getRawMany();
    return rows.map((r) => ({
      ...r,
      excursionId: Number(r.excursionId),
      guideId: Number(r.guideId),
      capacity: Number(r.capacity),
      taken: Number(r.taken),
    }));
  }

  async updateGroup(id: number, dto: UpdateGroupDto) {
    return this.dataSource.transaction('READ COMMITTED', async (manager) => {
      const group = await manager.findOne(TourGroup, {
        where: { id },
        lock: { mode: 'pessimistic_write' },
      });
      if (!group) throw new NotFoundException('Группа не найдена');
      if (group.status !== 'scheduled')
        throw new ConflictException(
          'Изменять можно только запланированную группу',
        );
      if (group.startsAt <= new Date())
        throw new ConflictException(
          'Группа уже началась, изменения невозможны',
        );

      if (dto.startsAt !== undefined) {
        const startsAt = new Date(dto.startsAt);
        if (Number.isNaN(startsAt.getTime()))
          throw new BadRequestException('Некорректная дата начала');
        if (startsAt <= new Date())
          throw new BadRequestException('Дата группы должна быть в будущем');
        group.startsAt = startsAt;
      }
      if (dto.guideId !== undefined) {
        if (!(await manager.existsBy(GuideProfile, { userId: dto.guideId })))
          throw new NotFoundException('Профиль гида не найден');
        group.guideId = dto.guideId;
      }
      if (dto.capacity !== undefined) {
        const raw = await manager
          .createQueryBuilder(Booking, 'b')
          .select('COALESCE(SUM(b.seats), 0)', 'taken')
          .where('b.groupId = :id', { id })
          .andWhere("b.status <> 'cancelled'")
          .getRawOne<{ taken: string }>();
        const taken = Number(raw?.taken ?? 0);
        if (dto.capacity < taken)
          throw new ConflictException(
            `Нельзя уменьшить вместимость: уже занято ${taken} мест`,
          );
        group.capacity = dto.capacity;
      }
      try {
        // save по сущности из findOne: guide/excursion не загружались, обновятся только поля
        return await manager.save(group);
      } catch (error) {
        throw this.mapGroupError(error);
      }
    });
  }

  // Отмена группы: все активные записи отменяются вместе с ней
  async cancelGroup(id: number) {
    return this.dataSource.transaction('READ COMMITTED', async (manager) => {
      const group = await manager.findOne(TourGroup, {
        where: { id },
        lock: { mode: 'pessimistic_write' },
      });
      if (!group) throw new NotFoundException('Группа не найдена');
      if (group.status !== 'scheduled')
        throw new ConflictException(
          'Отменить можно только запланированную группу',
        );
      group.status = 'cancelled';
      await manager.save(group);
      const res = await manager.update(
        Booking,
        { groupId: id, status: 'confirmed' },
        { status: 'cancelled' },
      );
      return { id, status: group.status, cancelledBookings: res.affected ?? 0 };
    });
  }

  // ---------- удаление ----------

  // Экскурсию с группами удалить нельзя (история записей): её скрывают из каталога
  async deleteExcursion(id: number) {
    const excursion = await this.excursions.findOneBy({ id });
    if (!excursion) throw new NotFoundException('Экскурсия не найдена');
    if ((await this.groups.countBy({ excursionId: id })) > 0) {
      if (excursion.isActive) await this.excursions.update(id, { isActive: false });
      return {
        result: 'deactivated',
        message: 'У экскурсии есть группы: она скрыта из каталога, но не удалена',
      };
    }
    const files = await this.images.filePathsFor(id);
    await this.excursions.delete(id); // записи о фото удаляются каскадом
    await this.images.unlinkFiles(files);
    return { result: 'deleted' };
  }

  // Группу с записями удалить нельзя: её отменяют (записи при этом сохраняются как история)
  async deleteGroup(id: number) {
    const group = await this.groups.findOneBy({ id });
    if (!group) throw new NotFoundException('Группа не найдена');
    const bookings = await this.dataSource
      .getRepository(Booking)
      .countBy({ groupId: id });
    if (bookings > 0)
      throw new ConflictException(
        'У группы есть записи: удалить её нельзя, отмените группу',
      );
    await this.groups.delete(id);
    return { result: 'deleted' };
  }

  async deleteGuide(id: number) {
    const profile = await this.dataSource
      .getRepository(GuideProfile)
      .findOneBy({ userId: id });
    if (!profile) throw new NotFoundException('Гид не найден');
    if ((await this.groups.countBy({ guideId: id })) > 0)
      throw new ConflictException(
        'У гида есть группы (в том числе проведённые): удалить его нельзя',
      );
    await this.users.delete(id); // профиль гида удаляется каскадом
    return { result: 'deleted' };
  }

  // ---------- категории ----------

  async createCategory(dto: CategoryDto) {
    try {
      return await this.categories.save(
        this.categories.create({ name: dto.name }),
      );
    } catch (e) {
      throw this.mapCategoryError(e);
    }
  }

  async updateCategory(id: number, dto: CategoryDto) {
    const category = await this.categories.findOneBy({ id });
    if (!category) throw new NotFoundException('Категория не найдена');
    category.name = dto.name;
    try {
      return await this.categories.save(category);
    } catch (e) {
      throw this.mapCategoryError(e);
    }
  }

  async deleteCategory(id: number) {
    if (!(await this.categories.existsBy({ id })))
      throw new NotFoundException('Категория не найдена');
    if ((await this.excursions.countBy({ categoryId: id })) > 0)
      throw new ConflictException(
        'В категории есть экскурсии: сначала перенесите или удалите их',
      );
    await this.categories.delete(id);
    return { result: 'deleted' };
  }

  private mapCategoryError(error: unknown) {
    if ((error as { code?: string }).code === 'ER_DUP_ENTRY')
      return new ConflictException('Категория с таким названием уже существует');
    return error;
  }

  // Фото любой экскурсии (в том числе неактивной) для админки
  listImages(excursionId: number) {
    return this.images.listFor(excursionId);
  }

  listCategories() {
    return this.categories.find({ order: { name: 'ASC' } });
  }

  listExcursions() {
    return this.excursions.find({
      relations: { category: true },
      order: { id: 'ASC' },
    });
  }

  listGuides() {
    return this.dataSource.getRepository(GuideProfile).find({
      relations: { user: true },
      order: { userId: 'ASC' },
    });
  }
}
