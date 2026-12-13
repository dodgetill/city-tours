import { describe, expect, it } from 'vitest';
import { detectMime } from './images.service.js';

// Тип файла определяется по первым байтам, а не по имени или заголовку от клиента
describe('detectMime', () => {
  it('распознаёт JPEG', () => {
    expect(detectMime(Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0x00]))).toBe('image/jpeg');
  });

  it('распознаёт PNG', () => {
    const png = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00]);
    expect(detectMime(png)).toBe('image/png');
  });

  it('распознаёт WebP', () => {
    const webp = Buffer.concat([Buffer.from('RIFF'), Buffer.alloc(4), Buffer.from('WEBP'), Buffer.alloc(2)]);
    expect(detectMime(webp)).toBe('image/webp');
  });

  it('отклоняет текст и исполняемые файлы, даже если они названы .png', () => {
    expect(detectMime(Buffer.from('MZ this is not an image'))).toBeNull();
    expect(detectMime(Buffer.from('<svg xmlns="http://www.w3.org/2000/svg"></svg>'))).toBeNull();
  });

  it('отклоняет пустой и слишком короткий файл', () => {
    expect(detectMime(Buffer.alloc(0))).toBeNull();
    expect(detectMime(Buffer.from([0xff, 0xd8]))).toBeNull();
  });
});
