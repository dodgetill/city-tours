import {
  IsEmail,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
  MinLength,
} from 'class-validator';

export class RegisterDto {
  @IsEmail({}, { message: 'Укажите корректный email' })
  @MaxLength(255)
  email: string;

  @IsString()
  @MinLength(8, { message: 'Пароль должен быть не короче 8 символов' })
  @MaxLength(72, { message: 'Пароль не должен быть длиннее 72 символов' })
  password: string;

  @IsString()
  @MinLength(2, { message: 'Имя слишком короткое' })
  @MaxLength(150)
  fullName: string;

  @IsOptional()
  @Matches(/^\+?\d{10,15}$/, {
    message: 'Телефон: только цифры, можно с + в начале (10–15 цифр)',
  })
  phone?: string;
}
