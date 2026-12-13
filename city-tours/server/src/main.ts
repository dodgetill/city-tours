import { NestFactory } from '@nestjs/core';
import { NestExpressApplication } from '@nestjs/platform-express';
import { ValidationPipe } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module.js';
import { UPLOADS_DIR } from './excursions/images.service.js';
import { PayloadTooLargeFilter } from './common/payload-too-large.filter.js';

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule);
  app.enableCors(); // чтобы Vue-клиент (другой порт) мог обращаться к API
  app.useStaticAssets(UPLOADS_DIR, { prefix: '/uploads' }); // загруженные фото: /uploads/...
  app.useGlobalFilters(new PayloadTooLargeFilter());
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true, // выбрасывает лишние поля
      forbidNonWhitelisted: true, // а если они есть — отвечает ошибкой 400
      transform: true, // превращает строки из URL в числа
    }),
  );

  const config = new DocumentBuilder()
    .setTitle('Городские экскурсии API')
    .setDescription(
      'Запись на экскурсии: каталог, авторизация, записи, администрирование',
    )
    .setVersion('1.0')
    .addBearerAuth()
    .build();
  SwaggerModule.setup('docs', app, SwaggerModule.createDocument(app, config));

  await app.listen(process.env.PORT ?? 3000);
}
await bootstrap();
