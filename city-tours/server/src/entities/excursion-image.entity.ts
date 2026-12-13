import {
  Column,
  CreateDateColumn,
  Entity,
  JoinColumn,
  ManyToOne,
  PrimaryGeneratedColumn,
  type Relation,
} from 'typeorm';
import { Excursion } from './excursion.entity.js';

@Entity('excursion_images')
export class ExcursionImage {
  @PrimaryGeneratedColumn({ type: 'int', unsigned: true })
  id: number;

  @Column({ name: 'excursion_id', type: 'int', unsigned: true })
  excursionId: number;

  @ManyToOne(() => Excursion, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'excursion_id' })
  excursion: Relation<Excursion>;

  @Column({ name: 'file_path', type: 'varchar', length: 500 })
  filePath: string;

  @Column({
    name: 'mime_type',
    type: 'enum',
    enum: ['image/jpeg', 'image/png', 'image/webp'],
  })
  mimeType: 'image/jpeg' | 'image/png' | 'image/webp';

  @Column({ name: 'size_bytes', type: 'int', unsigned: true })
  sizeBytes: number;

  @CreateDateColumn({ name: 'uploaded_at' })
  uploadedAt: Date;
}
