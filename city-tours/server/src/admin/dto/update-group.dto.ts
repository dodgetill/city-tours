import { Type } from 'class-transformer';
import { IsDateString, IsInt, IsOptional, Max, Min } from 'class-validator';

export class UpdateGroupDto {
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  guideId?: number;

  @IsOptional()
  @IsDateString()
  startsAt?: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(65535)
  capacity?: number;
}
