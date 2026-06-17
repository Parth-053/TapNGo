import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type SeatHoldDocument = SeatHold & Document;

// Tracks temporarily held seats (10 min window before payment)
@Schema({ timestamps: true })
export class SeatHold {
  @Prop({ required: true })
  busId!: string;

  @Prop({ required: true })
  travelDate!: Date;

  @Prop({ type: [String], required: true })
  seatNumbers!: string[];

  @Prop({ type: Types.ObjectId, ref: 'User', required: true })
  userId!: Types.ObjectId;

  @Prop({ required: true })
  holdToken!: string;

  @Prop({ required: true })
  expiresAt!: Date; // Auto-release after 10 minutes

  @Prop({ default: 'active' })
  status!: 'active' | 'released' | 'confirmed';
}

export const SeatHoldSchema = SchemaFactory.createForClass(SeatHold);

// TTL index — MongoDB auto-deletes expired holds
SeatHoldSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });
SeatHoldSchema.index({ holdToken: 1 });
SeatHoldSchema.index({ busId: 1, travelDate: 1 });
