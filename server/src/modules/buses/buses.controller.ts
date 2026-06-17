import {
  Controller,
  Post,
  Get,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { BusesService } from './buses.service';
import { SearchBusDto } from './dto/search-bus.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { ResponseUtil } from '../../common/utils/response.util';

@Controller('buses')
@UseGuards(JwtAuthGuard)
export class BusesController {
  constructor(private readonly busesService: BusesService) {}

  // POST /api/v1/buses/search
  @Post('search')
  async searchBuses(@Body() dto: SearchBusDto) {
    const buses = await this.busesService.searchBuses(dto);
    return ResponseUtil.success(buses, `Found ${buses.length} buses`);
  }

  // GET /api/v1/buses/:busId/seats?routeId=xxx
  @Get(':busId/seats')
  async getSeatLayout(
    @Param('busId') busId: string,
    @Query('routeId') routeId: string,
  ) {
    const layout = await this.busesService.getSeatLayout(busId, routeId);
    return ResponseUtil.success(layout, 'Seat layout fetched');
  }

  // POST /api/v1/buses/seats/hold
  @Post('seats/hold')
  async holdSeats(@Body() body: { busId: string; seatNumbers: string[] }) {
    const result = await this.busesService.holdSeats(
      body.busId,
      body.seatNumbers,
    );
    return ResponseUtil.success(result, 'Seats held successfully');
  }

  // POST /api/v1/buses/seats/release
  @Post('seats/release')
  async releaseSeats(@Body() body: { holdToken: string }) {
    const result = await this.busesService.releaseSeats(body.holdToken);
    return ResponseUtil.success({ released: result }, 'Seats released');
  }
}
