import {
  Injectable,
  BadRequestException,
  Logger,
  UnauthorizedException,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'crypto';
import Razorpay = require('razorpay');

import { Payment, PaymentDocument } from './schemas/payment.schema';
import { BookingsService } from '../bookings/bookings.service';
import { BusesService } from '../buses/buses.service';
import { TicketsService } from '../tickets/tickets.service';
import {
  NotificationsService,
  NotificationBooking,
} from '../notifications/notifications.service';
import { BookingDocument } from '../bookings/schemas/booking.schema';

export interface PendingBookingData {
  providerFare: number;
  route?: {
    source?: string;
    destination?: string;
  };
  [key: string]: unknown;
}

@Injectable()
export class PaymentsService {
  private readonly logger = new Logger(PaymentsService.name);
  private razorpay: Razorpay;

  constructor(
    @InjectModel(Payment.name) private paymentModel: Model<PaymentDocument>,
    private configService: ConfigService,
    private bookingsService: BookingsService,
    private busesService: BusesService,
    private ticketsService: TicketsService,
    private notificationsService: NotificationsService,
  ) {
    this.razorpay = new Razorpay({
      key_id: this.configService.get<string>('RAZORPAY_KEY_ID') || '',
      key_secret: this.configService.get<string>('RAZORPAY_KEY_SECRET') || '',
    });
  }

  // ─── Step 1: Create Razorpay Order ───────────────────────────────────────
  async createOrder(userId: string, bookingData: PendingBookingData) {
    const platformFee = this.configService.get<number>('PLATFORM_FEE', 10);
    const providerFare = Number(bookingData.providerFare) || 0;
    const totalAmount = providerFare + platformFee;

    const razorpayOrder = await this.razorpay.orders.create({
      amount: totalAmount * 100,
      currency: 'INR',
      receipt: `receipt_${Date.now()}`,
      notes: {
        userId,
        source: bookingData.route?.source || '',
        destination: bookingData.route?.destination || '',
      },
    });

    const payment = await this.paymentModel.create({
      userId: new Types.ObjectId(userId),
      razorpayOrderId: razorpayOrder.id,
      providerFare,
      platformFee,
      totalAmount,
      status: 'created',
      pendingBookingData: bookingData,
    });

    this.logger.log(
      `Razorpay order created: ${razorpayOrder.id} for ₹${totalAmount}`,
    );

    return {
      orderId: razorpayOrder.id,
      amount: totalAmount,
      amountInPaise: totalAmount * 100,
      currency: 'INR',
      keyId: this.configService.get<string>('RAZORPAY_KEY_ID'),
      paymentDbId: payment._id,
    };
  }

  // ─── Step 2: Verify Payment + Create Booking ──────────────────────────────
  async verifyAndConfirm(
    userId: string,
    razorpayOrderId: string,
    razorpayPaymentId: string,
    razorpaySignature: string,
  ) {
    const keySecret =
      this.configService.get<string>('RAZORPAY_KEY_SECRET') || '';
    const expectedSignature = crypto
      .createHmac('sha256', keySecret)
      .update(`${razorpayOrderId}|${razorpayPaymentId}`)
      .digest('hex');

    if (expectedSignature !== razorpaySignature) {
      throw new UnauthorizedException('Invalid signature.');
    }

    const payment = await this.paymentModel.findOne({ razorpayOrderId });
    if (!payment || payment.status === 'captured') {
      throw new BadRequestException('Payment not found or processed.');
    }

    payment.razorpayPaymentId = razorpayPaymentId;
    payment.razorpaySignature = razorpaySignature;
    payment.status = 'captured';
    payment.verifiedAt = new Date();
    await payment.save();

    const pendingData = payment.pendingBookingData;

    const providerResult =
      await this.busesService.confirmWithProvider(pendingData);

    const booking: BookingDocument = await this.bookingsService.createBooking(
      userId,
      pendingData as unknown as Parameters<BookingsService['createBooking']>[1],
      razorpayPaymentId,
      providerResult.providerBookingId,
    );

    payment.bookingId = booking.bookingId;
    await payment.save();

    this.ticketsService
      .generateTicket(booking)
      .then(async ({ ticketUrl, qrCode }) => {
        await this.bookingsService.updateTicket(
          booking.bookingId,
          ticketUrl,
          qrCode,
        );
        await this.notificationsService.sendBookingConfirmation(
          booking as unknown as NotificationBooking,
          ticketUrl,
        );
      })
      .catch((err) => this.logger.error('Ticket generation failed', err));

    return {
      bookingId: booking.bookingId,
      status: 'confirmed',
      totalAmount: payment.totalAmount,
      message: 'Payment successful!',
    };
  }

  // ─── Razorpay Webhook ─────────────────────────────────────────────────────
  handleWebhook(
    payload: Record<string, unknown>,
    signature: string,
    rawBody: Buffer,
  ) {
    const webhookSecret =
      this.configService.get<string>('RAZORPAY_WEBHOOK_SECRET') || '';

    const expectedSignature = crypto
      .createHmac('sha256', webhookSecret)
      .update(rawBody)
      .digest('hex');

    if (expectedSignature !== signature) {
      throw new UnauthorizedException('Invalid webhook signature');
    }

    if (payload.event === 'payment.captured') {
      const payloadObj = payload.payload as Record<string, unknown>;
      const paymentObj = payloadObj.payment as Record<string, unknown>;
      const entityObj = paymentObj.entity as Record<string, unknown>;
      this.logger.log(`Webhook: Payment captured ${String(entityObj.id)}`);
    }

    return { received: true };
  }
}
