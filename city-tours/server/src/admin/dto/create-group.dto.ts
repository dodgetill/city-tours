import { Type } from 'class-transformer';
import { IsDateString, IsInt, Max, Min } from 'class-validator';

export class CreateGroupDto {
  @Type(() => Number)
  @IsInt()
  @Min(1)
  excursionId: number;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  guideId: number;

  @IsDateString()
  startsAt: string;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(65535)
  capacity: number;
}
