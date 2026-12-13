import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Booking } from '../entities/booking.entity.js';
import { TourGroup } from '../entities/tour-group.entity.js';
import { User } from '../entities/user.entity.js';
import { Excursion } from '../entities/excursion.entity.js';
import { BookingsController } from './bookings.controller.js';
import { BookingsService } from './bookings.service.js';

@Module({
  imports: [TypeOrmModule.forFeature([Booking, TourGroup, User, Excursion])],
  controllers: [BookingsController],
  providers: [BookingsService],
})
export class BookingsModule {}
