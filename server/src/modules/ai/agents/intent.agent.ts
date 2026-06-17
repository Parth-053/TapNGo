import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { GoogleGenerativeAI, GenerativeModel } from '@google/generative-ai';
import dayjs from 'dayjs'; // Fixed import syntax
import { INTENT_EXTRACTION_PROMPT } from '../prompts/intent.prompt';

export interface ExtractedIntent {
  intent:
    | 'book_bus'
    | 'search_bus'
    | 'cancel_booking'
    | 'get_booking'
    | 'general_query'
    | 'greeting';
  source: string | null;
  destination: string | null;
  travelDate: string | null;
  timePreference: 'morning' | 'afternoon' | 'evening' | 'night' | null;
  busType: string | null;
  maxFare: number | null;
  passengers: number | null;
  missingFields: string[];
  clarificationNeeded: boolean;
  clarificationMessage: string | null;
}

@Injectable()
export class IntentAgent {
  private readonly logger = new Logger(IntentAgent.name);
  private genAI: GoogleGenerativeAI;
  private model: GenerativeModel; // Strict typing applied

  constructor(private configService: ConfigService) {
    const apiKey = configService.get<string>('GEMINI_API_KEY') || ''; // Handled undefined case
    this.genAI = new GoogleGenerativeAI(apiKey);
    this.model = this.genAI.getGenerativeModel({
      model: configService.get<string>('GEMINI_MODEL', 'gemini-2.0-flash'),
    });
  }

  async extractIntent(userMessage: string): Promise<ExtractedIntent> {
    try {
      const today = dayjs().format('YYYY-MM-DD');
      const tomorrow = dayjs().add(1, 'day').format('YYYY-MM-DD');
      const nextWeek = dayjs().add(7, 'day').format('YYYY-MM-DD');

      const prompt = INTENT_EXTRACTION_PROMPT.replace(/{TODAY}/g, today)
        .replace(/{TOMORROW}/g, tomorrow)
        .replace(/{NEXT_WEEK}/g, nextWeek);

      const result = await this.model.generateContent(
        `${prompt}\n\nUser message: "${userMessage}"`,
      );

      const responseText = result.response.text().trim();

      // Strip markdown code blocks if present
      const cleanJson = responseText
        .replace(/```json\n?/g, '')
        .replace(/```\n?/g, '')
        .trim();

      const parsed = JSON.parse(cleanJson) as ExtractedIntent;
      this.logger.log(
        `Intent extracted: ${parsed.intent} | ${parsed.source} → ${parsed.destination}`,
      );

      return parsed;
    } catch (error) {
      this.logger.error('Intent extraction failed', error);
      // Fallback — treat as general query
      return {
        intent: 'general_query',
        source: null,
        destination: null,
        travelDate: null,
        timePreference: null,
        busType: null,
        maxFare: null,
        passengers: null,
        missingFields: [],
        clarificationNeeded: false,
        clarificationMessage: null,
      };
    }
  }
}
