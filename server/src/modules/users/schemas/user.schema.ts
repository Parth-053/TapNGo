import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

export type UserDocument = User & Document;

export enum UserRole {
  USER = 'user',
  ADMIN = 'admin',
  SUPER_ADMIN = 'superadmin',
}

@Schema({ timestamps: true })
export class User {
  @Prop({
    required: true,
    type: String,
  })
  firebaseUid!: string;

  @Prop({
    required: true,
    type: String,
  })
  name!: string;

  @Prop({
    required: true,
    lowercase: true,
    type: String,
  })
  email!: string;

  @Prop({
    type: String,
    default: null,
  })
  phone!: string | null;

  @Prop({
    type: String,
    default: null,
  })
  photoUrl!: string | null;

  @Prop({
    type: String,
    enum: UserRole,
    default: UserRole.USER,
  })
  role!: UserRole;

  @Prop({
    type: Boolean,
    default: true,
  })
  isActive!: boolean;

  @Prop({
    type: Boolean,
    default: false,
  })
  isVerified!: boolean;

  @Prop({
    type: {
      seatType: {
        type: String,
        default: 'window',
      },
      busTypes: {
        type: [String],
        default: [],
      },
      language: {
        type: String,
        default: 'en',
      },
    },
    default: {},
  })
  preferences!: {
    seatType: string;
    busTypes: string[];
    language: string;
  };

  @Prop({
    type: Date,
    default: null,
  })
  lastLoginAt!: Date | null;

  @Prop({
    type: Number,
    default: 0,
  })
  totalBookings!: number;
}

export const UserSchema = SchemaFactory.createForClass(User);

// Indexes
UserSchema.index({ firebaseUid: 1 });
UserSchema.index({ email: 1 });
UserSchema.index({ phone: 1 });
