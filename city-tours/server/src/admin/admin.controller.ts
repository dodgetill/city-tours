import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  ParseIntPipe,
  Post,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { memoryStorage } from 'multer';
import { ApiBody, ApiConsumes } from '@nestjs/swagger';
import { ImagesService, MAX_IMAGE_SIZE } from '../excursions/images.service.js';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RolesGuard } from '../auth/roles.guard.js';
import { Roles } from '../auth/roles.decorator.js';
import { AdminService } from './admin.service.js';
import { CreateGuideDto } from './dto/create-guide.dto.js';
import { CreateExcursionDto } from './dto/create-excursion.dto.js';
import { UpdateExcursionDto } from './dto/update-excursion.dto.js';
import { UpdateGroupDto } from './dto/update-group.dto.js';
import { CreateGroupDto } from './dto/create-group.dto.js';
import { CategoryDto } from './dto/category.dto.js';

@ApiTags('Администратор')
@ApiBearerAuth()
@Controller('admin')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('admin')
export class AdminController {
  constructor(
    private readonly service: AdminService,
    private readonly images: ImagesService,
  ) {}

  @Get('categories')
  listCategories() {
    return this.service.listCategories();
  }

  @Post('categories')
  createCategory(@Body() dto: CategoryDto) {
    return this.service.createCategory(dto);
  }

  @Patch('categories/:id')
  updateCategory(
    @Param('id', ParseIntPipe) id: number,
    @Body() dto: CategoryDto,
  ) {
    return this.service.updateCategory(id, dto);
  }

  @Delete('categories/:id')
  deleteCategory(@Param('id', ParseIntPipe) id: number) {
    return this.service.deleteCategory(id);
  }

  @Delete('excursions/:id')
  deleteExcursion(@Param('id', ParseIntPipe) id: number) {
    return this.service.deleteExcursion(id);
  }

  @Delete('groups/:id')
  deleteGroup(@Param('id', ParseIntPipe) id: number) {
    return this.service.deleteGroup(id);
  }

  @Delete('guides/:id')
  deleteGuide(@Param('id', ParseIntPipe) id: number) {
    return this.service.deleteGuide(id);
  }

  @Get('excursions')
  listExcursions() {
    return this.service.listExcursions();
  }

  // multipart/form-data, поле "file": JPEG, PNG или WebP до 5 МБ
  @Post('excursions/:id/images')
  @ApiConsumes('multipart/form-data')
  @ApiBody({
    schema: {
      type: 'object',
      properties: { file: { type: 'string', format: 'binary' } },
      required: ['file'],
    },
  })
  @UseInterceptors(
    FileInterceptor('file', {
      storage: memoryStorage(),
      limits: { fileSize: MAX_IMAGE_SIZE, files: 1 },
    }),
  )
  uploadImage(
    @Param('id', ParseIntPipe) id: number,
    @UploadedFile() file: Express.Multer.File | undefined,
  ) {
    return this.images.upload(id, file);
  }

  @Delete('images/:id')
  deleteImage(@Param('id', ParseIntPipe) id: number) {
    return this.images.remove(id);
  }

  @Post('guides')
  createGuide(@Body() dto: CreateGuideDto) {
    return this.service.createGuide(dto);
  }

  @Get('guides')
  listGuides() {
    return this.service.listGuides();
  }

  @Post('excursions')
  createExcursion(@Body() dto: CreateExcursionDto) {
    return this.service.createExcursion(dto);
  }

  @Patch('excursions/:id')
  updateExcursion(
    @Param('id', ParseIntPipe) id: number,
    @Body() dto: UpdateExcursionDto,
  ) {
    return this.service.updateExcursion(id, dto);
  }

  @Get('excursions/:id/images')
  listImages(@Param('id', ParseIntPipe) id: number) {
    return this.service.listImages(id);
  }

  @Get('groups')
  listGroups() {
    return this.service.listGroups();
  }

  @Patch('groups/:id')
  updateGroup(
    @Param('id', ParseIntPipe) id: number,
    @Body() dto: UpdateGroupDto,
  ) {
    return this.service.updateGroup(id, dto);
  }

  @Patch('groups/:id/cancel')
  cancelGroup(@Param('id', ParseIntPipe) id: number) {
    return this.service.cancelGroup(id);
  }

  @Post('groups')
  createGroup(@Body() dto: CreateGroupDto) {
    return this.service.createGroup(dto);
  }
}
