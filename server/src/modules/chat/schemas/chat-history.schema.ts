import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type ChatHistoryDocument = ChatHistory & Document;

@Schema({ timestamps: true })
export class ChatHistory {
  @Prop({ type: Types.ObjectId, ref: 'User', required: true })
  userId!: Types.ObjectId;

  @Prop({ required: true, unique: true })
  sessionId!: string;

  @Prop({
    type: [
      {
        role: { type: String, enum: ['user', 'assistant'], required: true },
        content: { type: String, required: true },
        timestamp: { type: Date, default: Date.now },
        metadata: {
          intent: String,
          action: String,
          extractedData: Object,
        },
      },
    ],
    default: [],
  })
  messages!: {
    role: 'user' | 'assistant';
    content: string;
    timestamp: Date;
    metadata?: {
      intent?: string;
      action?: string;
      extractedData?: Record<string, unknown>;
    };
  }[];

  // FIX: Added activeBookingData to save the slot-filling state
  @Prop({ type: Object, default: {} })
  activeBookingData!: Record<string, any>;

  @Prop({ default: true })
  isActive!: boolean;

  @Prop({ default: null })
  lastMessageAt!: Date;
}

export const ChatHistorySchema = SchemaFactory.createForClass(ChatHistory);
ChatHistorySchema.index({ userId: 1 });
ChatHistorySchema.index({ sessionId: 1 });
ChatHistorySchema.index({ lastMessageAt: -1 });
