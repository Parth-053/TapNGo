import {
  Injectable,
  NotFoundException,
  BadRequestException,
  Logger,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { ConfigService } from '@nestjs/config';
import {
  Booking,
  BookingDocument,
  BookingStatus,
} from './schemas/booking.schema';
import { CreateBookingDto, CancelBookingDto } from './dto/booking.dto';

interface AggregationResult {
  total: number;
}

@Injectable()
export class BookingsService {
  private readonly logger = new Logger(BookingsService.name);

  constructor(
    @InjectModel(Booking.name) private bookingModel: Model<BookingDocument>,
    private configService: ConfigService,
  ) {}

  // ─── Create Booking (called AFTER payment verified) ───────────────────────
  async createBooking(
    userId: string,
    dto: CreateBookingDto,
    paymentId: string,
    providerBookingId: string,
  ): Promise<BookingDocument> {
    const platformFee = this.configService.get<number>('PLATFORM_FEE', 10);
    const totalAmount = dto.providerFare + platformFee;

    const bookingId = await this.generateBookingId();

    const booking = await this.bookingModel.create({
      bookingId,
      userId: new Types.ObjectId(userId),
      busId: dto.busId,
      busName: dto.busName,
      busType: dto.busType,
      operatorName: dto.operatorName,
      route: {
        ...dto.route,
        travelDate: new Date(dto.route.travelDate),
      },
      passengers: dto.passengers,
      payment: {
        providerFare: dto.providerFare,
        platformFee,
        totalAmount,
        paymentId,
        paymentStatus: 'paid',
      },
      providerBookingId,
      status: BookingStatus.CONFIRMED,
      contactPhone: dto.contactPhone,
      contactEmail: dto.contactEmail,
    });

    this.logger.log(`Booking created: ${booking.bookingId} for user ${userId}`);
    return booking;
  }

  // ─── Get Booking by ID ────────────────────────────────────────────────────
  async getBookingById(
    bookingId: string,
    userId?: string,
  ): Promise<BookingDocument> {
    // Inline object safely handles conditional variables without explicit typing issues
    const booking = await this.bookingModel
      .findOne({
        bookingId,
        ...(userId ? { userId: new Types.ObjectId(userId) } : {}),
      })
      .populate('userId', 'name email phone')
      .exec();

    if (!booking) {
      throw new NotFoundException(`Booking ${bookingId} not found`);
    }
    return booking;
  }

  // ─── Get User's Bookings ──────────────────────────────────────────────────
  async getUserBookings(userId: string, page: number = 1, limit: number = 10) {
    const skip = (page - 1) * limit;
    const [bookings, total] = await Promise.all([
      this.bookingModel
        .find({ userId: new Types.ObjectId(userId) })
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .exec(),
      this.bookingModel
        .countDocuments({ userId: new Types.ObjectId(userId) })
        .exec(),
    ]);

    return { bookings, total, page, limit };
  }

  // ─── Cancel Booking ───────────────────────────────────────────────────────
  async cancelBooking(
    bookingId: string,
    userId: string,
    dto: CancelBookingDto,
  ): Promise<BookingDocument> {
    const booking = await this.getBookingById(bookingId, userId);

    if (booking.status === BookingStatus.CANCELLED) {
      throw new BadRequestException('Booking is already cancelled');
    }

    if (booking.status === BookingStatus.COMPLETED) {
      throw new BadRequestException('Completed bookings cannot be cancelled');
    }

    // Calculate refund (simple logic — enhance with real policy later)
    const travelDate = new Date(booking.route.travelDate);
    const now = new Date();
    const hoursUntilTravel =
      (travelDate.getTime() - now.getTime()) / (1000 * 60 * 60);

    let refundAmount = 0;
    if (hoursUntilTravel > 24) {
      refundAmount = booking.payment.providerFare; // Full refund
    } else if (hoursUntilTravel > 6) {
      refundAmount = booking.payment.providerFare * 0.5; // 50% refund
    }
    // < 6 hours: no refund

    const updated = await this.bookingModel.findOneAndUpdate(
      { bookingId, userId: new Types.ObjectId(userId) },
      {
        $set: {
          status: BookingStatus.CANCELLED,
          cancellationReason: dto.reason,
          refundAmount,
          'payment.paymentStatus': refundAmount > 0 ? 'refunded' : 'paid',
        },
      },
      { new: true },
    );

    if (!updated) {
      throw new NotFoundException(`Booking ${bookingId} not found`);
    }

    this.logger.log(`Booking ${bookingId} cancelled. Refund: ₹${refundAmount}`);
    return updated;
  }

  // ─── Update Ticket URL (after PDF generation) ─────────────────────────────
  async updateTicket(bookingId: string, ticketUrl: string, qrCode: string) {
    const updated = await this.bookingModel.findOneAndUpdate(
      { bookingId },
      { $set: { ticketUrl, qrCode } },
      { new: true },
    );

    if (!updated) {
      throw new NotFoundException(`Booking ${bookingId} not found`);
    }

    return updated;
  }

  // ─── Admin: Get all bookings ───────────────────────────────────────────────
  async getAllBookings(page: number = 1, limit: number = 20, status?: string) {
    const skip = (page - 1) * limit;
    const filter = status ? { status: status as BookingStatus } : {};

    const [bookings, total] = await Promise.all([
      this.bookingModel
        .find(filter)
        .populate('userId', 'name email phone')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .exec(),
      this.bookingModel.countDocuments(filter).exec(),
    ]);

    return { bookings, total, page, limit };
  }

  // ─── Revenue Stats ────────────────────────────────────────────────────────
  async getRevenueStats() {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const [totalRevenue, todayRevenue, totalCommission, totalBookings] =
      await Promise.all([
        this.bookingModel.aggregate<AggregationResult>([
          {
            $match: {
              status: BookingStatus.CONFIRMED,
              'payment.paymentStatus': 'paid',
            },
          },
          { $group: { _id: null, total: { $sum: '$payment.totalAmount' } } },
        ]),
        this.bookingModel.aggregate<AggregationResult>([
          {
            $match: {
              status: BookingStatus.CONFIRMED,
              'payment.paymentStatus': 'paid',
              createdAt: { $gte: today },
            },
          },
          { $group: { _id: null, total: { $sum: '$payment.totalAmount' } } },
        ]),
        this.bookingModel.aggregate<AggregationResult>([
          {
            $match: {
              status: BookingStatus.CONFIRMED,
              'payment.paymentStatus': 'paid',
            },
          },
          { $group: { _id: null, total: { $sum: '$payment.platformFee' } } },
        ]),
        this.bookingModel
          .countDocuments({
            status: BookingStatus.CONFIRMED,
          })
          .exec(),
      ]);

    return {
      totalRevenue: totalRevenue[0]?.total ?? 0,
      todayRevenue: todayRevenue[0]?.total ?? 0,
      totalCommission: totalCommission[0]?.total ?? 0,
      totalBookings,
    };
  }

  // ─── Generate Unique Booking ID ───────────────────────────────────────────
  private async generateBookingId(): Promise<string> {
    const year = new Date().getFullYear();
    const count = await this.bookingModel.countDocuments().exec();
    const padded = String(count + 1).padStart(6, '0');
    return `YAT-${year}-${padded}`;
  }
}
