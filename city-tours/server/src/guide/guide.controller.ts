import {
  Controller,
  Get,
  Param,
  ParseIntPipe,
  Patch,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RolesGuard } from '../auth/roles.guard.js';
import { Roles } from '../auth/roles.decorator.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import type { AuthUser } from '../auth/auth.types.js';
import { GuideService } from './guide.service.js';

@ApiTags('Гид')
@ApiBearerAuth()
@Controller('guide')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('guide')
export class GuideController {
  constructor(private readonly service: GuideService) {}

  @Get('groups')
  myGroups(@CurrentUser() user: AuthUser) {
    return this.service.myGroups(user.id);
  }

  @Patch('groups/:id/complete')
  complete(
    @CurrentUser() user: AuthUser,
    @Param('id', ParseIntPipe) id: number,
  ) {
    return this.service.complete(id, user.id);
  }
}
