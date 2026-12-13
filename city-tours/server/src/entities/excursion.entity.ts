import {
  Column,
  Entity,
  JoinColumn,
  ManyToOne,
  PrimaryGeneratedColumn,
  type Relation,
} from 'typeorm';
import { Category } from './category.entity.js';
import { decimalToNumber } from './transformers.js';

@Entity('excursions')
export class Excursion {
  @PrimaryGeneratedColumn({ type: 'int', unsigned: true })
  id: number;

  @Column({ name: 'category_id', type: 'int', unsigned: true })
  categoryId: number;

  @ManyToOne(() => Category)
  @JoinColumn({ name: 'category_id' })
  category: Relation<Category>;

  @Column({ type: 'varchar', length: 200 })
  title: string;

  @Column({ type: 'text' })
  description: string;

  @Column({ name: 'duration_min', type: 'smallint', unsigned: true })
  durationMin: number;

  @Column({
    type: 'decimal',
    precision: 10,
    scale: 2,
    transformer: decimalToNumber,
  })
  price: number;

  @Column({ name: 'meeting_point', type: 'varchar', length: 255 })
  meetingPoint: string;

  @Column({ name: 'is_active', type: 'boolean', default: true })
  isActive: boolean;
}
