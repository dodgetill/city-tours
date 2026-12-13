import { Controller, Get, Query } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { GroupsService } from './groups.service.js';
import { QueryGroupsDto } from './dto/query-groups.dto.js';

@ApiTags('Каталог')
@Controller('groups')
export class GroupsController {
  constructor(private readonly service: GroupsService) {}

  // GET /groups?search=старый&categoryId=1&page=1&limit=10
  @Get()
  findAll(@Query() query: QueryGroupsDto) {
    return this.service.findAll(query);
  }
}
