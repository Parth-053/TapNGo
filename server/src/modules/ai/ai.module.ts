import { Module } from '@nestjs/common';
import { AiController } from './ai.controller';
import { AiService } from './ai.service';
import { IntentAgent } from './agents/intent.agent';
import { RecommendationAgent } from './agents/recommendation.agent';
import { SearchAgent } from './agents/search.agent';
import { SeatAgent } from './agents/seat.agent';
import { BookingAgent } from './agents/booking.agent';
import { AuthModule } from '../auth/auth.module';
import { BusesModule } from '../buses/buses.module';
import { BookingsModule } from '../bookings/bookings.module';

@Module({
  imports: [AuthModule, BusesModule, BookingsModule],
  controllers: [AiController],
  providers: [
    AiService,
    IntentAgent,
    RecommendationAgent,
    SearchAgent,
    SeatAgent,
    BookingAgent,
  ],
  exports: [AiService],
})
export class AiModule {}
