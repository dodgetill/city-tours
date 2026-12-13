import {
  Column,
  Entity,
  JoinColumn,
  ManyToOne,
  OneToMany,
  PrimaryGeneratedColumn,
  type Relation,
} from 'typeorm';
import { Excursion } from './excursion.entity.js';
import { GuideProfile } from './guide-profile.entity.js';
import { Booking } from './booking.entity.js';

export type GroupStatus = 'scheduled' | 'cancelled' | 'completed';

@Entity('tour_groups')
export class TourGroup {
  @PrimaryGeneratedColumn({ type: 'int', unsigned: true })
  id: number;

  @Column({ name: 'excursion_id', type: 'int', unsigned: true })
  excursionId: number;

  @ManyToOne(() => Excursion)
  @JoinColumn({ name: 'excursion_id' })
  excursion: Relation<Excursion>;

  @Column({ name: 'guide_id', type: 'int', unsigned: true })
  guideId: number;

  @ManyToOne(() => GuideProfile)
  @JoinColumn({ name: 'guide_id', referencedColumnName: 'userId' })
  guide: Relation<GuideProfile>;

  @Column({ name: 'starts_at', type: 'datetime' })
  startsAt: Date;

  @Column({ type: 'smallint', unsigned: true })
  capacity: number;

  @Column({
    type: 'enum',
    enum: ['scheduled', 'cancelled', 'completed'],
    default: 'scheduled',
  })
  status: GroupStatus;

  @OneToMany(() => Booking, (booking) => booking.group)
  bookings: Relation<Booking[]>;
}
