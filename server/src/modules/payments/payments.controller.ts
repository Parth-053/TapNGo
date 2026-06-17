import {
  Controller,
  Post,
  Body,
  UseGuards,
  Req,
  Headers,
  HttpCode,
  HttpStatus,
  RawBodyRequest,
  BadRequestException,
} from '@nestjs/common';
import { IsString, IsNotEmpty, IsNumber } from 'class-validator';
import { PaymentsService, PendingBookingData } from './payments.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { ResponseUtil } from '../../common/utils/response.util';
import { Request } from 'express';

export interface AuthenticatedUser {
  _id: string;
  email?: string;
  role?: string;
}

class CreateOrderDto {
  @IsNumber()
  providerFare!: number;

  bookingData!: PendingBookingData; // Strongly typed instead of 'any'
}

class VerifyPaymentDto {
  @IsString()
  @IsNotEmpty()
  razorpayOrderId!: string;

  @IsString()
  @IsNotEmpty()
  razorpayPaymentId!: string;

  @IsString()
  @IsNotEmpty()
  razorpaySignature!: string;
}

@Controller('payments')
export class PaymentsController {
  constructor(private readonly paymentsService: PaymentsService) {}

  // POST /api/v1/payments/create-order
  // Step 1: Flutter calls this to get Razorpay order ID
  @Post('create-order')
  @UseGuards(JwtAuthGuard)
  async createOrder(
    @Body() dto: CreateOrderDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    const result = await this.paymentsService.createOrder(
      user._id,
      dto.bookingData,
    );
    return ResponseUtil.success(result, 'Payment order created');
  }

  // POST /api/v1/payments/verify
  // Step 2: Flutter calls this after Razorpay payment succeeds
  // ⚠️ We verify signature here — never trust Flutter's success callback
  @Post('verify')
  @UseGuards(JwtAuthGuard)
  @HttpCode(HttpStatus.OK)
  async verifyPayment(
    @Body() dto: VerifyPaymentDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    const result = await this.paymentsService.verifyAndConfirm(
      user._id,
      dto.razorpayOrderId,
      dto.razorpayPaymentId,
      dto.razorpaySignature,
    );
    return ResponseUtil.success(
      result,
      'Payment verified and booking confirmed!',
    );
  }

  // POST /api/v1/payments/webhook
  // Razorpay sends events here — backup for missed verifications
  @Post('webhook')
  @HttpCode(HttpStatus.OK)
  razorpayWebhook(
    @Req() req: RawBodyRequest<Request>,
    @Headers('x-razorpay-signature') signature: string,
    @Body() payload: Record<string, unknown>,
  ) {
    const rawBody = req.rawBody;
    if (!rawBody) {
      throw new BadRequestException('Raw body is missing from webhook request');
    }

    // handleWebhook is synchronous, so no 'await' needed
    const result = this.paymentsService.handleWebhook(
      payload,
      signature,
      rawBody,
    );
    return result;
  }
}
