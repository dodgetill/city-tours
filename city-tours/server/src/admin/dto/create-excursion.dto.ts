import { Type } from 'class-transformer';
import {
  IsBoolean,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';

export class CreateExcursionDto {
  @Type(() => Number)
  @IsInt()
  @Min(1)
  categoryId: number;

  @IsString()
  @MinLength(2)
  @MaxLength(200)
  title: string;

  @IsString()
  @MinLength(5)
  description: string;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(65535)
  durationMin: number;

  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  price: number;

  @IsString()
  @MinLength(2)
  @MaxLength(255)
  meetingPoint: string;

  @IsOptional()
  @IsBoolean() // без @Type(Boolean): иначе строка "false" превратилась бы в true
  isActive?: boolean;
}
