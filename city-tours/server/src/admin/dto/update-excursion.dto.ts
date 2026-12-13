import { PartialType } from '@nestjs/swagger';
import { CreateExcursionDto } from './create-excursion.dto.js';

// Все поля необязательны: можно менять любые, в том числе isActive (скрыть/показать экскурсию)
export class UpdateExcursionDto extends PartialType(CreateExcursionDto) {}
