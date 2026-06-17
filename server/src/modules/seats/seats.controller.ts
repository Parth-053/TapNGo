import { Controller, Get, Post, Body, Query, UseGuards } from '@nestjs/common';
import { SeatsService } from './seats.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { ResponseUtil } from '../../common/utils/response.util';
import { IsString, IsNotEmpty, IsArray, IsDateString } from 'class-validator';

export interface AuthenticatedUser {
  _id: string;
  email?: string;
  role?: string;
}

class HoldSeatDto {
  @IsString()
  busId!: string;

  @IsArray()
  seatNumbers!: string[];

  @IsDateString()
  travelDate!: string;
}

class ReleaseSeatDto {
  @IsString()
  @IsNotEmpty()
  holdToken!: string;
}

@Controller('seats')
@UseGuards(JwtAuthGuard)
export class SeatsController {
  constructor(private readonly seatsService: SeatsService) {}

  // GET /api/v1/seats/layout?busId=xxx&routeId=xxx&travelDate=2024-01-15
  @Get('layout')
  async getSeatLayout(
    @Query('busId') busId: string,
    @Query('routeId') routeId: string,
    @Query('travelDate') travelDate: string,
  ) {
    const layout = await this.seatsService.getSeatLayout(
      busId,
      routeId,
      travelDate,
    );
    return ResponseUtil.success(layout, 'Seat layout fetched');
  }

  // POST /api/v1/seats/hold
  @Post('hold')
  async holdSeats(
    @Body() dto: HoldSeatDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    const result = await this.seatsService.holdSeats(
      user._id,
      dto.busId,
      dto.seatNumbers,
      dto.travelDate,
    );
    return ResponseUtil.success(result, 'Seats held for 10 minutes');
  }

  // POST /api/v1/seats/release
  @Post('release')
  async releaseSeats(
    @Body() dto: ReleaseSeatDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    const result = await this.seatsService.releaseSeats(
      dto.holdToken,
      user._id,
    );
    return ResponseUtil.success(result, 'Seats released');
  }
}
