import { Injectable, BadRequestException, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { ConfigService } from '@nestjs/config';
import { SeatHold, SeatHoldDocument } from './schemas/seat.schema';
import { BusesService } from '../buses/buses.service';
import { v4 as uuidv4 } from 'uuid';

@Injectable()
export class SeatsService {
  private readonly logger = new Logger(SeatsService.name);

  constructor(
    @InjectModel(SeatHold.name) private seatHoldModel: Model<SeatHoldDocument>,
    private busesService: BusesService,
    private configService: ConfigService,
  ) {}

  // ─── Get Seat Layout ──────────────────────────────────────────────────────
  async getSeatLayout(busId: string, routeId: string, travelDate: string) {
    const layout = await this.busesService.getSeatLayout(busId, routeId);

    // Overlay held seats from DB
    const heldSeats = await this.getActiveHolds(busId, travelDate);

    layout.seats = layout.seats.map((seat) => {
      if (seat.status === 'available' && heldSeats.includes(seat.seatNumber)) {
        return { ...seat, status: 'blocked' }; // Show as temporarily blocked
      }
      return seat;
    });

    return layout;
  }

  // ─── Hold Seats ───────────────────────────────────────────────────────────
  async holdSeats(
    userId: string,
    busId: string,
    seatNumbers: string[],
    travelDate: string,
  ) {
    const holdMinutes = this.configService.get<number>('SEAT_HOLD_MINUTES', 10);

    // Check if any seat is already held by another user
    const conflicting = await this.seatHoldModel.findOne({
      busId,
      travelDate: new Date(travelDate),
      seatNumbers: { $in: seatNumbers },
      status: 'active',
      expiresAt: { $gt: new Date() },
    });

    if (conflicting) {
      throw new BadRequestException(
        'One or more selected seats are temporarily held. Please try again in a few minutes.',
      );
    }

    const holdToken = uuidv4();
    const expiresAt = new Date(Date.now() + holdMinutes * 60 * 1000);

    // Also hold via provider
    await this.busesService.holdSeats(busId, seatNumbers);

    // Removed unused const 'hold' assignment to fix no-unused-vars error
    await this.seatHoldModel.create({
      busId,
      travelDate: new Date(travelDate),
      seatNumbers,
      userId: new Types.ObjectId(userId),
      holdToken,
      expiresAt,
      status: 'active',
    });

    this.logger.log(
      `Seats held: ${seatNumbers.join(', ')} | Token: ${holdToken}`,
    );

    return {
      holdToken,
      expiresAt,
      holdMinutes,
      seats: seatNumbers,
    };
  }

  // ─── Release Seats ────────────────────────────────────────────────────────
  async releaseSeats(holdToken: string, userId: string) {
    const hold = await this.seatHoldModel.findOneAndUpdate(
      { holdToken, userId: new Types.ObjectId(userId), status: 'active' },
      { $set: { status: 'released' } },
      { new: true },
    );

    if (!hold) {
      return { released: false, message: 'Hold not found or already expired' };
    }

    await this.busesService.releaseSeats(holdToken);
    this.logger.log(`Seats released: ${hold.seatNumbers.join(', ')}`);

    return { released: true };
  }

  // ─── Confirm Hold (after payment) ─────────────────────────────────────────
  async confirmHold(holdToken: string) {
    return this.seatHoldModel.findOneAndUpdate(
      { holdToken },
      { $set: { status: 'confirmed' } },
    );
  }

  // ─── Get Active Holds for a Bus+Date ──────────────────────────────────────
  private async getActiveHolds(
    busId: string,
    travelDate: string,
  ): Promise<string[]> {
    const holds = await this.seatHoldModel.find({
      busId,
      travelDate: new Date(travelDate),
      status: 'active',
      expiresAt: { $gt: new Date() },
    });

    return holds.flatMap((h) => h.seatNumbers);
  }
}
