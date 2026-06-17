import { Injectable } from '@nestjs/common';
import {
  IBusProvider,
  SearchParams,
  BusSearchResult,
  SeatLayoutResult,
  SeatInfo,
} from './provider.interface';

@Injectable()
export class DummyProvider implements IBusProvider {
  readonly providerName = 'DummyProvider';

  // ─── Realistic Dummy Bus Data ──────────────────────────────────────────────
  private buses = [
    {
      busId: 'dummy_001',
      busName: 'Shyam Travels',
      busNumber: 'GJ01AB1234',
      busType: 'AC_SLEEPER',
      operatorName: 'Shyam Transport Co.',
      rating: 4.5,
      amenities: [
        'WiFi',
        'Charging Point',
        'Blanket',
        'Water Bottle',
        'AC',
        'Snacks',
        'Entertainment',
      ],
      totalSeats: 40,
      cancellationPolicy: 'Free cancellation before 6 hours of departure',
    },
    {
      busId: 'dummy_002',
      busName: 'Patel Travels Express',
      busNumber: 'RJ14CD5678',
      busType: 'VOLVO',
      operatorName: 'Patel Transport',
      rating: 4.2,
      amenities: ['Charging Point', 'AC', 'Newspaper'],
      totalSeats: 45,
      cancellationPolicy: 'Free cancellation before 12 hours of departure',
    },
    {
      busId: 'dummy_003',
      busName: 'Gujarat Express',
      busNumber: 'GJ05EF9012',
      busType: 'SLEEPER',
      operatorName: 'Gujarat Bus Services',
      rating: 3.8,
      amenities: ['Charging Point', 'Blanket'],
      totalSeats: 36,
      cancellationPolicy: 'No cancellation',
    },
    {
      busId: 'dummy_004',
      busName: 'Royal Rajasthan',
      busNumber: 'RJ02GH3456',
      busType: 'LUXURY',
      operatorName: 'Royal Transport',
      rating: 4.8,
      amenities: [
        'WiFi',
        'Charging Point',
        'Blanket',
        'Water Bottle',
        'AC',
        'Snacks',
        'Entertainment',
      ],
      totalSeats: 30,
      cancellationPolicy: 'Free cancellation before 24 hours of departure',
    },
    {
      busId: 'dummy_005',
      busName: 'Saurashtra Travels',
      busNumber: 'GJ09IJ7890',
      busType: 'NON_AC_SEATER',
      operatorName: 'Saurashtra Transport',
      rating: 3.5,
      amenities: ['Basic Seating'],
      totalSeats: 52,
      cancellationPolicy: 'No cancellation',
    },
    {
      busId: 'dummy_006',
      busName: 'Maruti Bus Lines',
      busNumber: 'GJ03KL2345',
      busType: 'AC_SEATER',
      operatorName: 'Maruti Travels',
      rating: 4.0,
      amenities: ['AC', 'Charging Point'],
      totalSeats: 48,
      cancellationPolicy: 'Free cancellation before 6 hours',
    },
  ];

  // Route schedules: source-destination → schedule
  private schedules: Record<
    string,
    {
      departureTime: string;
      arrivalTime: string;
      duration: string;
      fare: number;
    }[]
  > = {
    'AHMEDABAD-JAIPUR': [
      {
        departureTime: '06:00',
        arrivalTime: '18:00',
        duration: '12h 00m',
        fare: 750,
      },
      {
        departureTime: '14:00',
        arrivalTime: '02:00',
        duration: '12h 00m',
        fare: 850,
      },
      {
        departureTime: '21:00',
        arrivalTime: '09:00',
        duration: '12h 00m',
        fare: 950,
      },
      {
        departureTime: '22:30',
        arrivalTime: '10:30',
        duration: '12h 00m',
        fare: 1100,
      },
      {
        departureTime: '23:00',
        arrivalTime: '11:00',
        duration: '12h 00m',
        fare: 1350,
      },
      {
        departureTime: '08:00',
        arrivalTime: '16:00',
        duration: '08h 00m',
        fare: 600,
      },
    ],
    'AHMEDABAD-SURAT': [
      {
        departureTime: '07:00',
        arrivalTime: '11:30',
        duration: '4h 30m',
        fare: 350,
      },
      {
        departureTime: '13:00',
        arrivalTime: '17:30',
        duration: '4h 30m',
        fare: 300,
      },
      {
        departureTime: '20:00',
        arrivalTime: '00:30',
        duration: '4h 30m',
        fare: 400,
      },
      {
        departureTime: '22:00',
        arrivalTime: '02:30',
        duration: '4h 30m',
        fare: 450,
      },
      {
        departureTime: '09:00',
        arrivalTime: '13:00',
        duration: '4h 00m',
        fare: 250,
      },
      {
        departureTime: '17:00',
        arrivalTime: '21:30',
        duration: '4h 30m',
        fare: 280,
      },
    ],
    'AHMEDABAD-RAJKOT': [
      {
        departureTime: '06:30',
        arrivalTime: '11:00',
        duration: '4h 30m',
        fare: 320,
      },
      {
        departureTime: '12:00',
        arrivalTime: '16:30',
        duration: '4h 30m',
        fare: 280,
      },
      {
        departureTime: '18:00',
        arrivalTime: '22:30',
        duration: '4h 30m',
        fare: 350,
      },
      {
        departureTime: '21:30',
        arrivalTime: '02:00',
        duration: '4h 30m',
        fare: 400,
      },
      {
        departureTime: '08:00',
        arrivalTime: '12:00',
        duration: '4h 00m',
        fare: 220,
      },
      {
        departureTime: '15:00',
        arrivalTime: '19:30',
        duration: '4h 30m',
        fare: 260,
      },
    ],
    'AHMEDABAD-MUMBAI': [
      {
        departureTime: '07:00',
        arrivalTime: '15:00',
        duration: '8h 00m',
        fare: 650,
      },
      {
        departureTime: '20:00',
        arrivalTime: '04:00',
        duration: '8h 00m',
        fare: 750,
      },
      {
        departureTime: '22:00',
        arrivalTime: '06:00',
        duration: '8h 00m',
        fare: 850,
      },
      {
        departureTime: '23:30',
        arrivalTime: '07:30',
        duration: '8h 00m',
        fare: 1000,
      },
      {
        departureTime: '09:00',
        arrivalTime: '17:00',
        duration: '8h 00m',
        fare: 600,
      },
      {
        departureTime: '14:00',
        arrivalTime: '22:00',
        duration: '8h 00m',
        fare: 700,
      },
    ],
  };

  private boardingPoints: Record<
    string,
    { name: string; time: string; address: string }[]
  > = {
    AHMEDABAD: [
      { name: 'Paldi Bus Stand', time: '21:00', address: 'Paldi, Ahmedabad' },
      { name: 'Naroda Bus Depot', time: '21:30', address: 'Naroda, Ahmedabad' },
      { name: 'Iscon Circle', time: '21:45', address: 'Iscon, SG Highway' },
    ],
  };

  // ─── Search Buses ──────────────────────────────────────────────────────────
  searchBuses(params: SearchParams): Promise<BusSearchResult[]> {
    const routeKey = `${params.source.toUpperCase()}-${params.destination.toUpperCase()}`;
    const schedules = this.schedules[routeKey];

    if (!schedules) {
      // Return generic result for unknown routes
      return Promise.resolve(this.generateGenericResults(params));
    }

    const results: BusSearchResult[] = [];

    this.buses.forEach((bus, index) => {
      const schedule = schedules[index % schedules.length];
      const availableSeats =
        Math.floor(Math.random() * (bus.totalSeats - 5)) + 5;

      // Apply filters
      if (params.busType && bus.busType !== params.busType) return;
      if (params.maxFare && schedule.fare > params.maxFare) return;
      if (params.timePreference) {
        const hour = parseInt(schedule.departureTime.split(':')[0]);
        if (!this.matchesTimePreference(hour, params.timePreference)) return;
      }

      results.push({
        providerId: bus.busId,
        providerName: this.providerName,
        busId: bus.busId,
        busName: bus.busName,
        busNumber: bus.busNumber,
        busType: bus.busType,
        operatorName: bus.operatorName,
        source: params.source.toUpperCase(),
        destination: params.destination.toUpperCase(),
        departureTime: schedule.departureTime,
        arrivalTime: schedule.arrivalTime,
        duration: schedule.duration,
        fare: schedule.fare,
        availableSeats,
        totalSeats: bus.totalSeats,
        rating: bus.rating,
        amenities: bus.amenities,
        boardingPoints: this.boardingPoints[params.source.toUpperCase()] || [
          {
            name: `${params.source} Bus Stand`,
            time: schedule.departureTime,
            address: `Main Bus Stand, ${params.source}`,
          },
        ],
        droppingPoints: [
          {
            name: `${params.destination} Bus Stand`,
            time: schedule.arrivalTime,
            address: `Main Bus Stand, ${params.destination}`,
          },
        ],
        cancellationPolicy: bus.cancellationPolicy,
      });
    });

    return Promise.resolve(results.sort((a, b) => a.fare - b.fare));
  }

  // ─── Seat Layout ──────────────────────────────────────────────────────────
  getSeatLayout(busId: string): Promise<SeatLayoutResult> {
    const isSleeper =
      busId === 'dummy_001' || busId === 'dummy_003' || busId === 'dummy_004';

    const seats = this.generateSeatLayout(isSleeper);

    return Promise.resolve({
      busId,
      totalSeats: seats.length,
      rows: isSleeper ? 10 : 13,
      columns: isSleeper ? 2 : 4,
      upperDeck: isSleeper,
      seats,
    });
  }

  // ─── Seat Hold ────────────────────────────────────────────────────────────
  holdSeat(busId: string, seatNumbers: string[]): Promise<string> {
    // In real integration: call provider API to hold seat
    // Return hold token
    const token = `HOLD_${busId}_${seatNumbers.join('_')}_${Date.now()}`;
    return Promise.resolve(token);
  }

  releaseSeat(): Promise<boolean> {
    return Promise.resolve(true);
  }

  confirmBooking(): Promise<{ providerBookingId: string }> {
    return Promise.resolve({ providerBookingId: `DUMMY_${Date.now()}` });
  }

  cancelBooking(): Promise<{ refundAmount: number }> {
    return Promise.resolve({ refundAmount: 0 });
  }

  // ─── Private Helpers ──────────────────────────────────────────────────────
  private matchesTimePreference(hour: number, preference: string): boolean {
    switch (preference) {
      case 'morning':
        return hour >= 6 && hour < 12;
      case 'afternoon':
        return hour >= 12 && hour < 17;
      case 'evening':
        return hour >= 17 && hour < 21;
      case 'night':
        return hour >= 21 || hour < 6;
      default:
        return true;
    }
  }

  private generateSeatLayout(isSleeper: boolean): SeatInfo[] {
    const seats: SeatInfo[] = [];
    const bookedSeats = ['L1', 'L4', 'L7', 'U2', 'U5']; // Pre-booked for realism

    if (isSleeper) {
      // Sleeper: 2 columns lower + upper deck, 10 rows
      for (let row = 1; row <= 10; row++) {
        // Lower deck
        for (let col = 1; col <= 2; col++) {
          const seatNum = `L${(row - 1) * 2 + col}`;
          seats.push({
            seatNumber: seatNum,
            row,
            column: col,
            deck: 'lower',
            type: 'sleeper',
            isLadies: row === 1 && col === 1, // First seat ladies
            status: bookedSeats.includes(seatNum) ? 'booked' : 'available',
          });
        }
        // Upper deck
        for (let col = 1; col <= 2; col++) {
          const seatNum = `U${(row - 1) * 2 + col}`;
          seats.push({
            seatNumber: seatNum,
            row,
            column: col,
            deck: 'upper',
            type: 'sleeper',
            isLadies: false,
            status: bookedSeats.includes(seatNum) ? 'booked' : 'available',
          });
        }
      }
    } else {
      // Seater: 4 columns, 13 rows (2+2 layout with aisle)
      for (let row = 1; row <= 13; row++) {
        for (let col = 1; col <= 4; col++) {
          const seatNum = `S${(row - 1) * 4 + col}`;
          seats.push({
            seatNumber: seatNum,
            row,
            column: col,
            deck: 'lower',
            type: 'seater',
            isLadies: row === 1 && (col === 1 || col === 2),
            status: bookedSeats.includes(seatNum) ? 'booked' : 'available',
          });
        }
      }
    }

    return seats;
  }

  private generateGenericResults(params: SearchParams): BusSearchResult[] {
    return this.buses.slice(0, 3).map((bus, i) => ({
      providerId: bus.busId,
      providerName: this.providerName,
      busId: bus.busId,
      busName: bus.busName,
      busNumber: bus.busNumber,
      busType: bus.busType,
      operatorName: bus.operatorName,
      source: params.source.toUpperCase(),
      destination: params.destination.toUpperCase(),
      departureTime: ['08:00', '14:00', '22:00'][i],
      arrivalTime: ['16:00', '22:00', '06:00'][i],
      duration: '8h 00m',
      fare: [500, 650, 800][i],
      availableSeats: Math.floor(Math.random() * 30) + 5,
      totalSeats: bus.totalSeats,
      rating: bus.rating,
      amenities: bus.amenities,
      boardingPoints: [
        {
          name: `${params.source} Bus Stand`,
          time: ['08:00', '14:00', '22:00'][i],
          address: `Main Stand`,
        },
      ],
      droppingPoints: [
        {
          name: `${params.destination} Bus Stand`,
          time: ['16:00', '22:00', '06:00'][i],
          address: `Main Stand`,
        },
      ],
      cancellationPolicy: bus.cancellationPolicy,
    }));
  }
}
