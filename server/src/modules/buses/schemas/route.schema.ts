import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type RouteDocument = Route & Document;

@Schema({ timestamps: true })
export class Route {
  @Prop({ type: Types.ObjectId, ref: 'Bus', required: true })
  busId!: Types.ObjectId;

  @Prop({ required: true, uppercase: true })
  source!: string; // "AHMEDABAD"

  @Prop({ required: true, uppercase: true })
  destination!: string; // "JAIPUR"

  @Prop({ required: true })
  departureTime!: string; // "22:00"

  @Prop({ required: true })
  arrivalTime!: string; // "08:00"

  @Prop({ required: true })
  duration!: string; // "10h 00m"

  @Prop({ required: true })
  fare!: number; // 750

  @Prop({ required: true })
  travelDate!: Date;

  @Prop({ required: true })
  availableSeats!: number;

  @Prop({ default: true })
  isActive!: boolean;

  // Boarding and dropping points
  @Prop({
    type: [
      {
        name: String,
        time: String,
        address: String,
      },
    ],
    default: [],
  })
  boardingPoints!: { name: string; time: string; address: string }[];

  @Prop({
    type: [
      {
        name: String,
        time: String,
        address: String,
      },
    ],
    default: [],
  })
  droppingPoints!: { name: string; time: string; address: string }[];
}

export const RouteSchema = SchemaFactory.createForClass(Route);
RouteSchema.index({ source: 1, destination: 1, travelDate: 1 });
RouteSchema.index({ busId: 1 });
