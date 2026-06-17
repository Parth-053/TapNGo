import {
  Injectable,
  NestInterceptor,
  ExecutionContext,
  CallHandler,
} from '@nestjs/common';
import { Response } from 'express';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';

export interface ApiResponse<T> {
  success: boolean;
  statusCode: number;
  message: string;
  data: T;
  timestamp: string;
}

type ResponsePayload<T> = {
  message?: string;
  data?: T;
};

function isResponsePayload<T>(
  value: T | ResponsePayload<T>,
): value is ResponsePayload<T> {
  return typeof value === 'object' && value !== null;
}

@Injectable()
export class ResponseInterceptor<T> implements NestInterceptor<
  T | ResponsePayload<T>,
  ApiResponse<T>
> {
  intercept(
    context: ExecutionContext,
    next: CallHandler<T | ResponsePayload<T>>,
  ): Observable<ApiResponse<T>> {
    const response = context.switchToHttp().getResponse<Response>();
    const statusCode = response.statusCode;

    return next.handle().pipe(
      map((data) => {
        const isPayload = isResponsePayload(data);
        const message =
          isPayload && typeof data.message === 'string'
            ? data.message
            : 'Success';

        const responseData =
          isPayload && data.data !== undefined ? data.data : (data as T);

        return {
          success: true,
          statusCode,
          message,
          data: responseData,
          timestamp: new Date().toISOString(),
        };
      }),
    );
  }
}
