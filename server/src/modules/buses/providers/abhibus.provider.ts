import { Injectable } from '@nestjs/common';
import {
  IBusProvider,
  BusSearchResult,
  SeatLayoutResult,
} from './provider.interface';

// ─── AbhiBus Provider ─────────────────────────────────────────────────────────
// TODO: Implement with AbhiBus Partner API
// API Docs: https://www.abhibus.com/developer
// Contact: api@abhibus.com
// ─────────────────────────────────────────────────────────────────────────────
@Injectable()
export class AbhibusProvider implements IBusProvider {
  readonly providerName = 'AbhiBus';

  searchBuses(): Promise<BusSearchResult[]> {
    return Promise.reject(new Error('AbhiBus integration not yet implemented'));
  }

  getSeatLayout(): Promise<SeatLayoutResult> {
    return Promise.reject(new Error('AbhiBus integration not yet implemented'));
  }

  holdSeat(): Promise<string> {
    return Promise.reject(new Error('AbhiBus integration not yet implemented'));
  }

  releaseSeat(): Promise<boolean> {
    return Promise.reject(new Error('AbhiBus integration not yet implemented'));
  }

  confirmBooking(): Promise<{ providerBookingId: string }> {
    return Promise.reject(new Error('AbhiBus integration not yet implemented'));
  }

  cancelBooking(): Promise<{ refundAmount: number }> {
    return Promise.reject(new Error('AbhiBus integration not yet implemented'));
  }
}
