import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

export type BusDocument = Bus & Document;

export enum BusType {
  NON_AC_SEATER = 'NON_AC_SEATER',
  AC_SEATER = 'AC_SEATER',
  SLEEPER = 'SLEEPER',
  AC_SLEEPER = 'AC_SLEEPER',
  SEMI_SLEEPER = 'SEMI_SLEEPER',
  VOLVO = 'VOLVO',
  LUXURY = 'LUXURY',
}

@Schema({ timestamps: true })
export class Bus {
  @Prop({ required: true })
  providerId!: string; // "dummy_001" or "redbus_xyz"

  @Prop({ required: true })
  providerName!: string; // "DummyProvider" | "RedBus"

  @Prop({ required: true })
  busName!: string; // "Shyam Travels Express"

  @Prop({ required: true })
  busNumber!: string;

  @Prop({ type: String, enum: BusType, required: true })
  busType!: BusType;

  @Prop({ required: true })
  operatorName!: string;

  @Prop({ required: true })
  totalSeats!: number;

  @Prop({ type: [String], default: [] })
  amenities!: string[]; // ['WiFi', 'Charging Point', 'Blanket', 'Water Bottle']

  @Prop({ default: 4.0, min: 0, max: 5 })
  rating!: number;

  @Prop({ default: 0 })
  totalRatings!: number;

  @Prop({
    type: {
      rows: Number,
      columns: Number,
      upperDeck: Boolean,
      layout: [
        {
          seatNumber: String,
          row: Number,
          column: Number,
          deck: { type: String, enum: ['lower', 'upper'] },
          type: { type: String, enum: ['seater', 'sleeper'] },
          isLadies: { type: Boolean, default: false },
          status: {
            type: String,
            enum: ['available', 'booked', 'blocked'],
            default: 'available',
          },
        },
      ],
    },
    required: true,
  })
  seatLayout!: {
    rows: number;
    columns: number;
    upperDeck: boolean;
    layout: {
      seatNumber: string;
      row: number;
      column: number;
      deck: 'lower' | 'upper';
      type: 'seater' | 'sleeper';
      isLadies: boolean;
      status: 'available' | 'booked' | 'blocked';
    }[];
  };

  @Prop({ default: true })
  isActive!: boolean;
}

export const BusSchema = SchemaFactory.createForClass(Bus);
BusSchema.index({ providerId: 1 });
BusSchema.index({ busType: 1 });
