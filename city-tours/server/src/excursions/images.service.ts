import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { randomUUID } from 'node:crypto';
import { mkdir, unlink, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { Repository } from 'typeorm';
import { Excursion } from '../entities/excursion.entity.js';
import { ExcursionImage } from '../entities/excursion-image.entity.js';

export const UPLOADS_DIR = join(process.cwd(), 'uploads');
export const MAX_IMAGE_SIZE = 5 * 1024 * 1024; // совпадает с CHECK в базе

type Mime = ExcursionImage['mimeType'];

// Тип определяем по первым байтам файла, а не по заголовку от клиента (его можно подделать)
export function detectMime(buf: Buffer): Mime | null {
  if (buf.length > 3 && buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff)
    return 'image/jpeg';
  if (
    buf.length > 8 &&
    buf
      .subarray(0, 8)
      .equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))
  )
    return 'image/png';
  if (
    buf.length > 12 &&
    buf.subarray(0, 4).toString() === 'RIFF' &&
    buf.subarray(8, 12).toString() === 'WEBP'
  )
    return 'image/webp';
  return null;
}
const EXT: Record<Mime, string> = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
};

@Injectable()
export class ImagesService {
  constructor(
    @InjectRepository(ExcursionImage)
    private readonly images: Repository<ExcursionImage>,
    @InjectRepository(Excursion)
    private readonly excursions: Repository<Excursion>,
  ) {}

  async upload(excursionId: number, file: Express.Multer.File | undefined) {
    if (!file) throw new BadRequestException('Приложите файл в поле "file"');
    if (!(await this.excursions.existsBy({ id: excursionId })))
      throw new NotFoundException('Экскурсия не найдена');
    const mime = detectMime(file.buffer);
    if (!mime)
      throw new BadRequestException(
        'Допустимы только изображения JPEG, PNG и WebP',
      );

    const relPath = `excursions/${excursionId}/${randomUUID()}.${EXT[mime]}`;
    await mkdir(join(UPLOADS_DIR, 'excursions', String(excursionId)), {
      recursive: true,
    });
    await writeFile(join(UPLOADS_DIR, relPath), file.buffer);
    try {
      const saved = await this.images.save(
        this.images.create({
          excursionId,
          filePath: relPath,
          mimeType: mime,
          sizeBytes: file.size,
        }),
      );
      return Object.assign(saved, { url: `/uploads/${saved.filePath}` });
    } catch (e) {
      await unlink(join(UPLOADS_DIR, relPath)).catch(() => undefined); // не оставляем файл-сироту
      throw e;
    }
  }

  async remove(id: number) {
    const image = await this.images.findOneBy({ id });
    if (!image) throw new NotFoundException('Фото не найдено');
    await this.images.remove(image);
    await unlink(join(UPLOADS_DIR, image.filePath)).catch(() => undefined);
    return { deleted: true };
  }

  // Пути файлов экскурсии: нужны, чтобы после удаления экскурсии убрать фото с диска
  async filePathsFor(excursionId: number) {
    const rows = await this.images.find({ where: { excursionId } });
    return rows.map((r) => r.filePath);
  }

  async unlinkFiles(paths: string[]) {
    await Promise.all(
      paths.map((p) => unlink(join(UPLOADS_DIR, p)).catch(() => undefined)),
    );
  }

  async listFor(excursionId: number) {
    const rows = await this.images.find({
      where: { excursionId },
      order: { id: 'ASC' },
    });
    return rows.map((r) => ({
      id: r.id,
      url: `/uploads/${r.filePath}`,
      mimeType: r.mimeType,
    }));
  }
}
