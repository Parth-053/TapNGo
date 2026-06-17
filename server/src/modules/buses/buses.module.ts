import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { BusesController } from './buses.controller';
import { BusesService } from './buses.service';
import { DummyProvider } from './providers/dummy.provider';
import { RedbusProvider } from './providers/redbus.provider';
import { Bus, BusSchema } from './schemas/bus.schema';
import { Route, RouteSchema } from './schemas/route.schema';
import { AuthModule } from '../auth/auth.module';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: Bus.name, schema: BusSchema },
      { name: Route.name, schema: RouteSchema },
    ]),
    AuthModule,
  ],
  controllers: [BusesController],
  providers: [BusesService, DummyProvider, RedbusProvider],
  exports: [BusesService],
})
export class BusesModule {}
