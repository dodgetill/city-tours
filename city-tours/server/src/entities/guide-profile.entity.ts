import {
  Column,
  Entity,
  JoinColumn,
  OneToOne,
  PrimaryColumn,
  type Relation,
} from 'typeorm';
import { User } from './user.entity.js';

@Entity('guide_profiles')
export class GuideProfile {
  @PrimaryColumn({ name: 'user_id', type: 'int', unsigned: true })
  userId: number;

  @OneToOne(() => User, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: Relation<User>;

  @Column({ type: 'text', nullable: true })
  bio: string | null;

  @Column({
    name: 'experience_years',
    type: 'tinyint',
    unsigned: true,
    default: 0,
  })
  experienceYears: number;
}
