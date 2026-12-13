import { User } from './user.entity.js';
import { GuideProfile } from './guide-profile.entity.js';
import { Category } from './category.entity.js';
import { Excursion } from './excursion.entity.js';
import { ExcursionImage } from './excursion-image.entity.js';
import { TourGroup } from './tour-group.entity.js';
import { Booking } from './booking.entity.js';

// Список всех сущностей проекта: сюда добавляем новую сущность при появлении новой таблицы
export const entities = [
  User,
  GuideProfile,
  Category,
  Excursion,
  ExcursionImage,
  TourGroup,
  Booking,
];
