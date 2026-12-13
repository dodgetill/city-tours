import { IsInt, Max, Min } from 'class-validator';

export class CreateBookingDto {
  @IsInt({ message: 'groupId должен быть целым числом' })
  @Min(1)
  groupId: number;

  @IsInt({ message: 'Количество мест должно быть целым числом' })
  @Min(1, { message: 'Нужно занять минимум 1 место' })
  @Max(10, { message: 'За одну запись можно занять не больше 10 мест' })
  seats: number;
}
