import { Injectable, Logger } from '@nestjs/common';
import { BusesService } from '../../buses/buses.service';
import { ExtractedIntent } from './intent.agent';
import { BusSearchResult } from '../../buses/providers/provider.interface';
import dayjs from 'dayjs'; // Fixed import syntax

@Injectable()
export class SearchAgent {
  private readonly logger = new Logger(SearchAgent.name);

  constructor(private busesService: BusesService) {}

  async search(intent: ExtractedIntent): Promise<BusSearchResult[]> {
    // Validate required fields
    if (!intent.source || !intent.destination) {
      this.logger.warn('Search called without source/destination');
      return [];
    }

    const travelDate = intent.travelDate || dayjs().format('YYYY-MM-DD');

    this.logger.log(
      `SearchAgent: ${intent.source} → ${intent.destination} | ${travelDate}`,
    );

    try {
      const buses = await this.busesService.searchBuses({
        source: intent.source,
        destination: intent.destination,
        travelDate,
        busType: intent.busType || undefined,
        maxFare: intent.maxFare || undefined,
        timePreference: intent.timePreference || undefined,
      });

      this.logger.log(`SearchAgent found: ${buses.length} buses`);
      return buses;
    } catch (error) {
      this.logger.error('SearchAgent error:', error);
      return [];
    }
  }

  // Apply user-requested filters on already-fetched results
  applyFilters(
    buses: BusSearchResult[],
    filters: {
      maxFare?: number;
      busType?: string;
      timePreference?: string;
      minRating?: number;
    },
  ): BusSearchResult[] {
    return buses.filter((bus) => {
      if (filters.maxFare && bus.fare > filters.maxFare) return false;
      if (filters.busType && bus.busType !== filters.busType) return false;
      if (filters.minRating && bus.rating < filters.minRating) return false;
      return true;
    });
  }
}
