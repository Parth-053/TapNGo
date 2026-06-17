import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { SeatsController } from './seats.controller';
import { SeatsService } from './seats.service';
import { SeatHold, SeatHoldSchema } from './schemas/seat.schema';
import { AuthModule } from '../auth/auth.module';
import { BusesModule } from '../buses/buses.module';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: SeatHold.name, schema: SeatHoldSchema },
    ]),
    AuthModule,
    BusesModule,
  ],
  controllers: [SeatsController],
  providers: [SeatsService],
  exports: [SeatsService],
})
export class SeatsModule {}
