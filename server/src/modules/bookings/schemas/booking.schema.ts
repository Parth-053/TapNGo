import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type BookingDocument = Booking & Document;

export enum BookingStatus {
  PENDING = 'pending',
  CONFIRMED = 'confirmed',
  CANCELLED = 'cancelled',
  COMPLETED = 'completed',
}

@Schema({ timestamps: true })
export class Booking {
  @Prop({
    required: true,
    type: String,
  })
  bookingId!: string;

  @Prop({
    type: Types.ObjectId,
    ref: 'User',
    required: true,
  })
  userId!: Types.ObjectId;

  @Prop({
    required: true,
    type: String,
  })
  busId!: string;

  @Prop({
    required: true,
    type: String,
  })
  busName!: string;

  @Prop({
    required: true,
    type: String,
  })
  busType!: string;

  @Prop({
    required: true,
    type: String,
  })
  operatorName!: string;

  @Prop({
    type: {
      source: { type: String },
      destination: { type: String },
      travelDate: { type: Date },
      departureTime: { type: String },
      arrivalTime: { type: String },
      duration: { type: String },
      boardingPoint: { type: String },
      droppingPoint: { type: String },
    },
    required: true,
  })
  route!: {
    source: string;
    destination: string;
    travelDate: Date;
    departureTime: string;
    arrivalTime: string;
    duration: string;
    boardingPoint: string;
    droppingPoint: string;
  };

  @Prop({
    type: [
      {
        name: { type: String },
        age: { type: Number },
        gender: {
          type: String,
          enum: ['M', 'F', 'Other'],
        },
        seatNumber: { type: String },
        deck: {
          type: String,
          enum: ['lower', 'upper'],
        },
        seatType: {
          type: String,
          enum: ['seater', 'sleeper'],
        },
      },
    ],
    required: true,
  })
  passengers!: {
    name: string;
    age: number;
    gender: 'M' | 'F' | 'Other';
    seatNumber: string;
    deck: 'lower' | 'upper';
    seatType: 'seater' | 'sleeper';
  }[];

  @Prop({
    type: {
      providerFare: { type: Number },
      platformFee: { type: Number },
      totalAmount: { type: Number },
      paymentId: { type: String },
      paymentStatus: {
        type: String,
        enum: ['pending', 'paid', 'failed', 'refunded'],
        default: 'pending',
      },
    },
    required: true,
  })
  payment!: {
    providerFare: number;
    platformFee: number;
    totalAmount: number;
    paymentId: string;
    paymentStatus: 'pending' | 'paid' | 'failed' | 'refunded';
  };

  @Prop({
    type: String,
    default: null,
  })
  ticketUrl!: string | null;

  @Prop({
    type: String,
    default: null,
  })
  qrCode!: string | null;

  @Prop({
    type: String,
    default: null,
  })
  providerBookingId!: string | null;

  @Prop({
    type: String,
    enum: BookingStatus,
    default: BookingStatus.PENDING,
  })
  status!: BookingStatus;

  @Prop({
    type: String,
    default: null,
  })
  cancellationReason!: string | null;

  @Prop({
    type: Number,
    default: 0,
  })
  refundAmount!: number;

  @Prop({
    type: String,
    required: true,
  })
  contactPhone!: string;

  @Prop({
    type: String,
    required: true,
  })
  contactEmail!: string;
}

export const BookingSchema = SchemaFactory.createForClass(Booking);

BookingSchema.index({ bookingId: 1 });
BookingSchema.index({ userId: 1 });
BookingSchema.index({ status: 1 });
BookingSchema.index({ 'route.travelDate': 1 });
