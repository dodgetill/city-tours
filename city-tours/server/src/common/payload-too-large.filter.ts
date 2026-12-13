import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  PayloadTooLargeException,
} from '@nestjs/common';

// multer отвечает по-английски («File too large»): подменяем на понятное сообщение
@Catch(PayloadTooLargeException)
export class PayloadTooLargeFilter implements ExceptionFilter {
  catch(_exception: PayloadTooLargeException, host: ArgumentsHost) {
    host
      .switchToHttp()
      .getResponse()
      .status(413)
      .json({
        message: 'Файл слишком большой: максимум 5 МБ',
        error: 'Payload Too Large',
        statusCode: 413,
      });
  }
}
