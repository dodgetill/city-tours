import { Transform } from 'class-transformer';
import { IsString, MaxLength, MinLength } from 'class-validator';

export class CategoryDto {
  @Transform(({ value }) => (typeof value === 'string' ? value.trim() : value))
  @IsString({ message: 'Название должно быть строкой' })
  @MinLength(2, { message: 'Название слишком короткое (минимум 2 символа)' })
  @MaxLength(100, { message: 'Название не длиннее 100 символов' })
  name: string;
}
