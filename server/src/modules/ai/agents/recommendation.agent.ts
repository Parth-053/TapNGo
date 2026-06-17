import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { GoogleGenerativeAI, GenerativeModel } from '@google/generative-ai';
import { BusSearchResult } from '../../buses/providers/provider.interface';
import { RECOMMENDATION_PROMPT } from '../prompts/intent.prompt';

type ScoredBus = BusSearchResult & { score: number };

@Injectable()
export class RecommendationAgent {
  private readonly logger = new Logger(RecommendationAgent.name);
  private model: GenerativeModel;

  constructor(private configService: ConfigService) {
    const apiKey = configService.get<string>('GEMINI_API_KEY') || '';
    const genAI = new GoogleGenerativeAI(apiKey);
    this.model = genAI.getGenerativeModel({
      model: configService.get<string>('GEMINI_MODEL', 'gemini-2.0-flash'),
    });
  }

  // ─── Rank buses by score ──────────────────────────────────────────────────
  rankBuses(buses: BusSearchResult[]): BusSearchResult[] {
    return buses
      .map((bus) => ({
        ...bus,
        score: this.calculateScore(bus),
      }))
      .sort((a: ScoredBus, b: ScoredBus) => b.score - a.score)
      .slice(0, 6); // Top 6 results
  }

  // ─── AI-generated recommendation message ──────────────────────────────────
  async generateRecommendation(
    userQuery: string,
    buses: BusSearchResult[],
  ): Promise<string> {
    if (buses.length === 0) {
      return "Sorry, I couldn't find any buses for your route. Please try a different date or route.";
    }

    try {
      // Send only top 3 to AI to keep prompt small
      const top3 = buses.slice(0, 3).map((b) => ({
        name: b.busName,
        type: b.busType,
        fare: `₹${b.fare}`,
        rating: b.rating,
        departure: b.departureTime,
        amenities: b.amenities.slice(0, 3),
      }));

      const prompt = RECOMMENDATION_PROMPT.replace(
        '{USER_QUERY}',
        userQuery,
      ).replace('{SEARCH_RESULTS}', JSON.stringify(top3, null, 2));

      const result = await this.model.generateContent(prompt);
      return result.response.text().trim();
    } catch (error) {
      this.logger.error('Recommendation generation failed', error);
      // Fallback to template response
      const best = buses[0];
      return `I found ${buses.length} buses! ${best.busName} (${best.busType}) looks like the best option at ₹${best.fare} with ${best.rating}⭐ rating. Check out all options below!`;
    }
  }

  // ─── Score calculation for ranking ────────────────────────────────────────
  private calculateScore(bus: BusSearchResult): number {
    let score = 0;

    // Rating (0-50 points)
    score += bus.rating * 10;

    // Availability bonus (more seats = more reliable)
    if (bus.availableSeats > 20) score += 10;
    else if (bus.availableSeats > 10) score += 5;

    // Amenities bonus
    if (bus.amenities.includes('WiFi')) score += 3;
    if (bus.amenities.includes('Charging Point')) score += 2;
    if (bus.amenities.includes('AC')) score += 3;
    if (bus.amenities.includes('Blanket')) score += 2;

    // Bus type preference (AC types score higher)
    const typeScores: Record<string, number> = {
      LUXURY: 15,
      VOLVO: 12,
      AC_SLEEPER: 10,
      SLEEPER: 8,
      AC_SEATER: 7,
      SEMI_SLEEPER: 5,
      NON_AC_SEATER: 2,
    };
    score += typeScores[bus.busType] || 0;

    return score;
  }
}
