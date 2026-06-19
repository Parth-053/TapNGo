import { Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { v4 as uuidv4 } from 'uuid';
import {
  ChatHistory,
  ChatHistoryDocument,
} from './schemas/chat-history.schema';
import { AiService } from '../ai/ai.service';

@Injectable()
export class ChatService {
  private readonly logger = new Logger(ChatService.name);

  constructor(
    @InjectModel(ChatHistory.name)
    private chatHistoryModel: Model<ChatHistoryDocument>,
    private aiService: AiService,
  ) {}

  // ─── Process Message + Persist ────────────────────────────────────────────
  async sendMessage(userId: string, message: string, sessionId?: string) {
    // Get or create session
    const currentSessionId = sessionId || uuidv4();

    let session = await this.chatHistoryModel.findOne({
      sessionId: currentSessionId,
      userId: new Types.ObjectId(userId),
    });

    if (!session) {
      session = await this.chatHistoryModel.create({
        userId: new Types.ObjectId(userId),
        sessionId: currentSessionId,
        messages: [],
        lastMessageAt: new Date(),
        activeBookingData: {}, // FIX: Initialize empty state for new session
      });
    }

    // Build conversation history for AI context
    const history = session.messages.slice(-10).map((m) => ({
      role: m.role,
      content: m.content,
    }));

    // Call AI (FIX: Pass the active state to the AI service safely typed)
    const aiResponse = await this.aiService.processMessage(
      message,
      history,
      userId,
      session.activeBookingData as Record<string, unknown>,
    );

    // FIX: Extract updated state from AI response safely or keep old state
    const responseData = aiResponse.data as Record<string, unknown> | undefined;
    const updatedBookingData =
      (responseData?.updatedState as Record<string, unknown>) ||
      (session.activeBookingData as Record<string, unknown>);

    // Persist both user message and AI response
    const now = new Date();
    await this.chatHistoryModel.findOneAndUpdate(
      { sessionId: currentSessionId },
      {
        $push: {
          messages: {
            $each: [
              {
                role: 'user',
                content: message,
                timestamp: now,
                metadata: {},
              },
              {
                role: 'assistant',
                content: aiResponse.message,
                timestamp: now,
                metadata: {
                  action: aiResponse.action,
                },
              },
            ],
          },
        },
        $set: {
          lastMessageAt: now,
          activeBookingData: updatedBookingData, // FIX: Save the updated state permanently
        },
      },
    );

    return {
      sessionId: currentSessionId,
      response: aiResponse,
    };
  }

  // ─── Get Chat History ─────────────────────────────────────────────────────
  async getHistory(userId: string, sessionId?: string) {
    if (sessionId) {
      return this.chatHistoryModel.findOne({
        sessionId,
        userId: new Types.ObjectId(userId),
      });
    }

    // Return all sessions (list)
    return this.chatHistoryModel
      .find({ userId: new Types.ObjectId(userId) })
      .select('sessionId lastMessageAt messages')
      .sort({ lastMessageAt: -1 })
      .limit(20);
  }

  // ─── Delete Session ───────────────────────────────────────────────────────
  async deleteSession(userId: string, sessionId: string) {
    return this.chatHistoryModel.findOneAndDelete({
      sessionId,
      userId: new Types.ObjectId(userId),
    });
  }

  // ─── Get Suggested Prompts (onboarding) ──────────────────────────────────
  getSuggestedPrompts() {
    return [
      {
        emoji: '🚌',
        text: 'Book AC sleeper from Ahmedabad to Jaipur tomorrow night',
      },
      { emoji: '💰', text: 'Find cheapest bus to Surat today' },
      { emoji: '🌙', text: 'Night bus from Mumbai to Pune this weekend' },
      { emoji: '⭐', text: 'Best rated Volvo bus to Rajkot' },
      { emoji: '📋', text: 'Show my recent bookings' },
      { emoji: '❌', text: 'I want to cancel my booking' },
    ];
  }
}
