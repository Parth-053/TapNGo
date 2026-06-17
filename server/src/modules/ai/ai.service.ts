import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { GoogleGenerativeAI, GenerativeModel } from '@google/generative-ai';
import { IntentAgent, ExtractedIntent } from './agents/intent.agent';
import { RecommendationAgent } from './agents/recommendation.agent';
import { BusesService } from '../buses/buses.service';

export interface ChatMessage {
  role: 'user' | 'assistant';
  content: string;
}

export interface AiChatResponse {
  message: string; // AI text response
  action: string; // What should the app do
  data?: unknown; // Bus results, seat layout, etc (Replaced 'any' with 'unknown')
  quickReplies?: string[]; // Suggested next messages
}

@Injectable()
export class AiService {
  private readonly logger = new Logger(AiService.name);
  private model: GenerativeModel; // Strict typing applied

  constructor(
    private configService: ConfigService,
    private intentAgent: IntentAgent,
    private recommendationAgent: RecommendationAgent,
    private busesService: BusesService,
  ) {
    const apiKey = configService.get<string>('GEMINI_API_KEY') || ''; // Handled undefined case
    const genAI = new GoogleGenerativeAI(apiKey);
    this.model = genAI.getGenerativeModel({
      model: configService.get<string>('GEMINI_MODEL', 'gemini-2.0-flash'),
    });
  }

  // ─── Main Chat Handler ────────────────────────────────────────────────────
  async processMessage(
    userMessage: string,
    conversationHistory: ChatMessage[],
    userId: string,
  ): Promise<AiChatResponse> {
    this.logger.log(`Processing message from user ${userId}: "${userMessage}"`);

    // Step 1: Extract Intent
    const intent = await this.intentAgent.extractIntent(userMessage);
    this.logger.log(`Intent: ${intent.intent}`);

    // Step 2: Route based on intent
    switch (intent.intent) {
      case 'greeting':
        return this.handleGreeting(userMessage);

      case 'book_bus':
      case 'search_bus':
        return this.handleBusSearch(userMessage, intent);

      case 'cancel_booking':
        return this.handleCancelIntent();

      case 'get_booking':
        return this.handleGetBooking();

      case 'general_query':
      default:
        return this.handleGeneralQuery(userMessage, conversationHistory);
    }
  }

  // ─── Greeting Handler ─────────────────────────────────────────────────────
  private handleGreeting(message: string): AiChatResponse {
    const greetings = [
      'Namaste! 🙏 Main YatraAI hoon, aapka AI travel assistant. Aaj kahan jaana hai?',
      "Hello! I'm YatraAI, your smart bus booking assistant. Where would you like to travel today?",
      'Hi there! Ready to book your next journey? Just tell me where you want to go! 🚌',
    ];

    const isHindi =
      /[क-ह]/.test(message) || /namaste|kya|kahan|jana|hoon/i.test(message);

    return {
      message: isHindi ? greetings[0] : greetings[1],
      action: 'SHOW_SUGGESTIONS',
      quickReplies: [
        '🚌 Ahmedabad to Jaipur tomorrow',
        '🌙 Night bus to Mumbai',
        '💰 Cheapest bus to Surat today',
        '⭐ AC Sleeper to Rajkot',
      ],
    };
  }

  // ─── Bus Search Handler ───────────────────────────────────────────────────
  private async handleBusSearch(
    userMessage: string,
    intent: ExtractedIntent, // Replaced 'any' with strict type
  ): Promise<AiChatResponse> {
    // If fields are missing, ask for clarification
    if (intent.clarificationNeeded) {
      return {
        message: intent.clarificationMessage || 'Please provide more details.',
        action: 'AWAIT_INPUT',
        quickReplies: this.getClarificationQuickReplies(intent.missingFields),
      };
    }

    // All fields available — search!
    try {
      const buses = await this.busesService.searchBuses({
        source: intent.source || '',
        destination: intent.destination || '',
        travelDate: intent.travelDate || this.getTodayDate(),
        busType: intent.busType || undefined,
        maxFare: intent.maxFare || undefined,
        timePreference: intent.timePreference || undefined,
      });

      if (buses.length === 0) {
        return {
          message: `Sorry, no buses found from ${intent.source} to ${intent.destination} on ${intent.travelDate}. Would you like to try a different date?`,
          action: 'NO_RESULTS',
          quickReplies: [
            'Try tomorrow',
            'Try different date',
            'Show all bus types',
          ],
        };
      }

      // Rank buses
      const rankedBuses = this.recommendationAgent.rankBuses(buses);

      // Generate AI recommendation message
      const recommendationMessage =
        await this.recommendationAgent.generateRecommendation(
          userMessage,
          rankedBuses,
        );

      return {
        message: recommendationMessage,
        action: 'SHOW_BUS_RESULTS',
        data: {
          buses: rankedBuses,
          searchParams: {
            source: intent.source,
            destination: intent.destination,
            travelDate: intent.travelDate,
          },
        },
        quickReplies: [
          '🔽 Sort by price',
          '⭐ Sort by rating',
          '🌙 Night buses only',
          '💰 Under ₹500',
        ],
      };
    } catch (error) {
      this.logger.error('Bus search failed', error);
      return {
        message:
          'Oops! Something went wrong while searching for buses. Please try again.',
        action: 'ERROR',
      };
    }
  }

  // ─── Cancel Intent ────────────────────────────────────────────────────────
  private handleCancelIntent(): AiChatResponse {
    return {
      message:
        "I can help you cancel a booking. Please go to 'My Bookings' and select the booking you want to cancel, or tell me your Booking ID.",
      action: 'NAVIGATE_TO_BOOKINGS',
      quickReplies: ['Show my bookings', 'Enter booking ID'],
    };
  }

  // ─── Get Booking ──────────────────────────────────────────────────────────
  private handleGetBooking(): AiChatResponse {
    return {
      message: 'Let me show you your bookings! 📋',
      action: 'NAVIGATE_TO_BOOKINGS',
    };
  }

  // ─── General Query (Gemini conversational) ────────────────────────────────
  private async handleGeneralQuery(
    userMessage: string,
    history: ChatMessage[],
  ): Promise<AiChatResponse> {
    try {
      const systemContext = `You are YatraAI, a friendly Indian bus booking assistant. 
      Help users with travel queries, bus booking questions, and general travel advice.
      Keep answers short (under 80 words). Be friendly and helpful.
      If user asks to book a bus, guide them to describe their journey.`;

      // Build conversation for context
      const recentHistory = history.slice(-4); // Last 4 messages for context
      const contextMessages = recentHistory
        .map((m) => `${m.role === 'user' ? 'User' : 'Assistant'}: ${m.content}`)
        .join('\n');

      const fullPrompt = `${systemContext}\n\nConversation so far:\n${contextMessages}\n\nUser: ${userMessage}\nAssistant:`;

      const result = await this.model.generateContent(fullPrompt);
      const response = result.response.text().trim();

      return {
        message: response,
        action: 'GENERAL_RESPONSE',
        quickReplies: ['🚌 Book a bus', '📋 My bookings', '❓ Help'],
      };
    } catch (error) {
      this.logger.error('General query failed', error);
      return {
        message:
          "I'm here to help you book bus tickets! Just tell me where you'd like to go. 🚌",
        action: 'GENERAL_RESPONSE',
        quickReplies: ['Book a bus', 'My bookings'],
      };
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────
  private getTodayDate(): string {
    return new Date().toISOString().split('T')[0];
  }

  private getClarificationQuickReplies(missingFields: string[]): string[] {
    const replies: string[] = [];
    if (missingFields.includes('source')) {
      replies.push('From Ahmedabad', 'From Mumbai', 'From Delhi');
    }
    if (missingFields.includes('travelDate')) {
      replies.push('Today', 'Tomorrow', 'This weekend');
    }
    return replies.slice(0, 4);
  }
}
