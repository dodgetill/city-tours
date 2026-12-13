import {
  Column,
  CreateDateColumn,
  Entity,
  JoinColumn,
  ManyToOne,
  PrimaryGeneratedColumn,
  type Relation,
} from 'typeorm';
import { TourGroup } from './tour-group.entity.js';
import { User } from './user.entity.js';
import { decimalToNumber } from './transformers.js';

export type BookingStatus = 'confirmed' | 'cancelled' | 'attended';

// Столбец active_flag в базе вычисляемый (MySQL считает его сам),
// поэтому в сущность мы его намеренно не добавляем.
@Entity('bookings')
export class Booking {
  @PrimaryGeneratedColumn({ type: 'int', unsigned: true })
  id: number;

  @Column({ name: 'group_id', type: 'int', unsigned: true })
  groupId: number;

  @ManyToOne(() => TourGroup, (group) => group.bookings)
  @JoinColumn({ name: 'group_id' })
  group: Relation<TourGroup>;

  @Column({ name: 'user_id', type: 'int', unsigned: true })
  userId: number;

  @ManyToOne(() => User)
  @JoinColumn({ name: 'user_id' })
  user: Relation<User>;

  @Column({ type: 'tinyint', unsigned: true, default: 1 })
  seats: number;

  @Column({
    name: 'price_per_seat',
    type: 'decimal',
    precision: 10,
    scale: 2,
    transformer: decimalToNumber,
  })
  pricePerSeat: number;

  @Column({
    type: 'enum',
    enum: ['confirmed', 'cancelled', 'attended'],
    default: 'confirmed',
  })
  status: BookingStatus;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;
}
