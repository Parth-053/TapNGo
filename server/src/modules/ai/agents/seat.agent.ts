import { Injectable, Logger } from '@nestjs/common';
import { BusesService } from '../../buses/buses.service';
import {
  SeatLayoutResult,
  SeatInfo,
} from '../../buses/providers/provider.interface';

@Injectable()
export class SeatAgent {
  private readonly logger = new Logger(SeatAgent.name);

  constructor(private busesService: BusesService) {}

  // Get seat layout for a bus
  async getSeatLayout(
    busId: string,
    routeId: string,
  ): Promise<SeatLayoutResult> {
    return this.busesService.getSeatLayout(busId, routeId);
  }

  // Validate selected seats (not booked/blocked)
  validateSeatSelection(
    layout: SeatLayoutResult,
    selectedSeats: string[],
  ): { valid: boolean; invalidSeats: string[]; reason: string } {
    const invalidSeats: string[] = [];

    for (const seatNumber of selectedSeats) {
      const seat = layout.seats.find((s) => s.seatNumber === seatNumber);
      if (!seat) {
        invalidSeats.push(seatNumber);
      } else if (seat.status !== 'available') {
        invalidSeats.push(seatNumber);
      }
    }

    if (invalidSeats.length > 0) {
      return {
        valid: false,
        invalidSeats,
        reason: `Seats ${invalidSeats.join(', ')} are not available`,
      };
    }

    return { valid: true, invalidSeats: [], reason: '' };
  }

  // Auto-suggest best available seats
  suggestSeats(
    layout: SeatLayoutResult,
    count: number,
    preferences: {
      deck?: 'lower' | 'upper';
      isLadies?: boolean;
      consecutive?: boolean;
    } = {},
  ): SeatInfo[] {
    let available = layout.seats.filter((s) => s.status === 'available');

    // Apply preferences
    if (preferences.deck) {
      available = available.filter((s) => s.deck === preferences.deck);
    }
    if (preferences.isLadies) {
      available = available.filter((s) => s.isLadies);
    }

    // Prefer lower deck for comfort
    const lower = available.filter((s) => s.deck === 'lower');
    const pool = lower.length >= count ? lower : available;

    return pool.slice(0, count);
  }

  // Hold seats before payment
  async holdSeats(busId: string, seatNumbers: string[]) {
    return this.busesService.holdSeats(busId, seatNumbers);
  }

  // Release held seats (on timeout / cancel)
  async releaseSeats(holdToken: string) {
    return this.busesService.releaseSeats(holdToken);
  }
}
