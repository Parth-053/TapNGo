import { Injectable, Logger } from '@nestjs/common';
import { BookingsService } from '../../bookings/bookings.service';

export interface PrepareBookingParams {
  busId: string;
  busName: string;
  busType: string;
  operatorName: string;
  route: {
    source: string;
    destination: string;
    travelDate: string;
    departureTime: string;
    arrivalTime: string;
    duration: string;
    boardingPoint: string;
    droppingPoint: string;
  };
  passengers: {
    name: string;
    age: number;
    gender: 'M' | 'F' | 'Other';
    seatNumber: string;
    deck: 'lower' | 'upper';
    seatType: 'seater' | 'sleeper';
  }[];
  providerFare: number;
  contactPhone: string;
  contactEmail: string;
}

@Injectable()
export class BookingAgent {
  private readonly logger = new Logger(BookingAgent.name);

  constructor(private bookingsService: BookingsService) {}

  // Prepare booking payload from AI-collected data
  prepareBookingData(params: PrepareBookingParams) {
    this.logger.log(
      `BookingAgent: Preparing booking for ${params.passengers.length} passenger(s) | ${params.route.source} → ${params.route.destination}`,
    );

    return {
      ...params,
      totalAmount: params.providerFare + 10, // ₹10 platform fee
      preparedAt: new Date().toISOString(),
    };
  }

  // Get booking status
  async getBookingStatus(bookingId: string, userId: string) {
    const booking = await this.bookingsService.getBookingById(
      bookingId,
      userId,
    );

    return {
      bookingId: booking.bookingId,
      status: booking.status,
      route: booking.route,
      passengers: booking.passengers,
      paymentStatus: booking.payment.paymentStatus,
      ticketUrl: booking.ticketUrl,
    };
  }

  // Get user's recent bookings
  async getUserBookings(userId: string) {
    return this.bookingsService.getUserBookings(userId, 1, 5);
  }
}
