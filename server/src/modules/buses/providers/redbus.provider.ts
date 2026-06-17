import { Injectable } from '@nestjs/common';
import {
  IBusProvider,
  BusSearchResult,
  SeatLayoutResult,
} from './provider.interface';

// ─── RedBus Provider ─────────────────────────────────────────────────────────
// TODO: Implement with RedBus Partner API
// API Docs: https://partners.redbus.com/api-docs
// Get API access: partners@redbus.com
// ─────────────────────────────────────────────────────────────────────────────
@Injectable()
export class RedbusProvider implements IBusProvider {
  readonly providerName = 'RedBus';

  searchBuses(): Promise<BusSearchResult[]> {
    // TODO: Call RedBus Search API
    // GET https://api.redbus.com/v2/search
    // Headers: { 'X-Api-Key': process.env.REDBUS_API_KEY }
    // Params: { srcId, destId, doj (date of journey) }
    return Promise.reject(new Error('RedBus integration not yet implemented'));
  }

  getSeatLayout(): Promise<SeatLayoutResult> {
    // TODO: Call RedBus seat layout API
    return Promise.reject(new Error('RedBus integration not yet implemented'));
  }

  holdSeat(): Promise<string> {
    return Promise.reject(new Error('RedBus integration not yet implemented'));
  }

  releaseSeat(): Promise<boolean> {
    return Promise.reject(new Error('RedBus integration not yet implemented'));
  }

  confirmBooking(): Promise<{ providerBookingId: string }> {
    return Promise.reject(new Error('RedBus integration not yet implemented'));
  }

  cancelBooking(): Promise<{ refundAmount: number }> {
    return Promise.reject(new Error('RedBus integration not yet implemented'));
  }
}
