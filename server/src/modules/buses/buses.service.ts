import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { DummyProvider } from './providers/dummy.provider';
import { IBusProvider, SearchParams } from './providers/provider.interface';
import { SearchBusDto } from './dto/search-bus.dto';

@Injectable()
export class BusesService {
  private readonly logger = new Logger(BusesService.name);
  private provider: IBusProvider;

  constructor(
    private configService: ConfigService,
    private dummyProvider: DummyProvider,
  ) {
    // ─── Provider Selection ──────────────────────────────────────────────────
    const activeProvider = configService.get<string>('BUS_PROVIDER', 'dummy');

    switch (activeProvider) {
      case 'redbus':
        this.logger.warn('RedBus not implemented, falling back to dummy');
        this.provider = dummyProvider;
        break;
      default:
        this.provider = dummyProvider;
        this.logger.log('Using DummyProvider for bus data');
    }
  }

  // ─── Search Buses ──────────────────────────────────────────────────────────
  async searchBuses(dto: SearchBusDto) {
    this.logger.log(
      `Searching buses: ${dto.source} → ${dto.destination} on ${dto.travelDate}`,
    );

    const params: SearchParams = {
      source: dto.source,
      destination: dto.destination,
      travelDate: dto.travelDate,
      busType: dto.busType,
      maxFare: dto.maxFare,
      timePreference: dto.timePreference,
    };

    const buses = await this.provider.searchBuses(params);

    this.logger.log(`Found ${buses.length} buses`);
    return buses;
  }

  // ─── Get Seat Layout ──────────────────────────────────────────────────────
  async getSeatLayout(busId: string, routeId: string = 'default') {
    return this.provider.getSeatLayout(busId, routeId);
  }

  // ─── Hold Seats (10 min lock before payment) ──────────────────────────────
  async holdSeats(busId: string, seatNumbers: string[]) {
    const holdMinutes = this.configService.get<number>('SEAT_HOLD_MINUTES', 10);
    const token = await this.provider.holdSeat(busId, seatNumbers, holdMinutes);
    return {
      holdToken: token,
      expiresAt: new Date(Date.now() + holdMinutes * 60 * 1000),
      holdMinutes,
    };
  }

  // ─── Release Seats ────────────────────────────────────────────────────────
  async releaseSeats(holdToken: string) {
    return this.provider.releaseSeat(holdToken);
  }

  // ─── Confirm Booking with Provider ────────────────────────────────────────
  async confirmWithProvider(bookingData: Record<string, unknown>) {
    return this.provider.confirmBooking(bookingData);
  }

  // ─── Cancel with Provider ─────────────────────────────────────────────────
  async cancelWithProvider(providerBookingId: string) {
    return this.provider.cancelBooking(providerBookingId);
  }
}
