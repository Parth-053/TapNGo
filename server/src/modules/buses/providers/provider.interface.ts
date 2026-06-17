// ─── Adapter Pattern ──────────────────────────────────────────────────────────
// Every bus provider (Dummy, RedBus, AbhiBus) implements this interface.
// Backend service always calls this interface — never provider directly.
// To add a new provider: just implement IBusProvider and register it.
// ─────────────────────────────────────────────────────────────────────────────

export interface SearchParams {
  source: string;
  destination: string;
  travelDate: string; // YYYY-MM-DD
  busType?: string; // Optional filter
  maxFare?: number; // Optional budget filter
  timePreference?: string; // 'morning' | 'afternoon' | 'evening' | 'night'
}

export interface SeatInfo {
  seatNumber: string;
  row: number;
  column: number;
  deck: 'lower' | 'upper';
  type: 'seater' | 'sleeper';
  isLadies: boolean;
  status: 'available' | 'booked' | 'blocked';
  fare?: number;
}

export interface BusSearchResult {
  providerId: string;
  providerName: string;
  busId: string; // Internal DB ID or provider bus ID
  busName: string;
  busNumber: string;
  busType: string;
  operatorName: string;
  source: string;
  destination: string;
  departureTime: string;
  arrivalTime: string;
  duration: string;
  fare: number;
  availableSeats: number;
  totalSeats: number;
  rating: number;
  amenities: string[];
  boardingPoints: { name: string; time: string; address: string }[];
  droppingPoints: { name: string; time: string; address: string }[];
  cancellationPolicy: string;
}

export interface SeatLayoutResult {
  busId: string;
  totalSeats: number;
  rows: number;
  columns: number;
  upperDeck: boolean;
  seats: SeatInfo[];
}

export interface IBusProvider {
  readonly providerName: string;

  searchBuses(params: SearchParams): Promise<BusSearchResult[]>;
  getSeatLayout(busId: string, routeId: string): Promise<SeatLayoutResult>;
  holdSeat(
    busId: string,
    seatNumbers: string[],
    minutes: number,
  ): Promise<string>;
  releaseSeat(holdToken: string): Promise<boolean>;
  confirmBooking(
    bookingData: Record<string, unknown>,
  ): Promise<{ providerBookingId: string }>;
  cancelBooking(providerBookingId: string): Promise<{ refundAmount: number }>;
}
