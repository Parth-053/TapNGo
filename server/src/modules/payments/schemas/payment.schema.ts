import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type PaymentDocument = Payment & Document;

@Schema({ timestamps: true })
export class Payment {
  @Prop({ type: Types.ObjectId, ref: 'User', required: true })
  userId!: Types.ObjectId;

  @Prop({ required: true })
  razorpayOrderId!: string;

  @Prop({ default: null })
  razorpayPaymentId!: string;

  @Prop({ default: null })
  razorpaySignature!: string;

  @Prop({ required: true })
  providerFare!: number; // Bus fare

  @Prop({ required: true })
  platformFee!: number; // YatraAI commission

  @Prop({ required: true })
  totalAmount!: number; // Total paid by user

  @Prop({
    type: String,
    enum: ['UPI', 'CARD', 'NETBANKING', 'WALLET', 'UNKNOWN'],
    default: 'UNKNOWN',
  })
  paymentMethod!: string;

  @Prop({
    type: String,
    enum: ['created', 'captured', 'failed', 'refunded'],
    default: 'created',
  })
  status!: string;

  @Prop({ default: null })
  bookingId!: string; // Filled after booking confirmed

  @Prop({ default: null })
  failureReason!: string;

  @Prop({ default: null })
  verifiedAt!: Date;

  // Booking data stored temporarily until booking is confirmed
  @Prop({ type: Object, default: null })
  pendingBookingData!: Record<string, unknown>;
}

export const PaymentSchema = SchemaFactory.createForClass(Payment);
PaymentSchema.index({ razorpayOrderId: 1 });
PaymentSchema.index({ userId: 1 });
PaymentSchema.index({ status: 1 });
