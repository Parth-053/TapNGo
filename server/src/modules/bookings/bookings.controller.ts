import {
  Controller,
  Get,
  Put,
  Body,
  Param,
  Query,
  UseGuards,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { BookingsService } from './bookings.service';
import { CancelBookingDto } from './dto/booking.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles, UserRole } from '../../common/decorators/roles.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { ResponseUtil } from '../../common/utils/response.util';

export interface AuthenticatedUser {
  _id: string;
  email?: string;
  role?: string;
}

@Controller('bookings')
@UseGuards(JwtAuthGuard)
export class BookingsController {
  constructor(private readonly bookingsService: BookingsService) {}

  // GET /api/v1/bookings/my — User's booking history
  @Get('my')
  async getMyBookings(
    @CurrentUser() user: AuthenticatedUser,
    @Query('page') page: number = 1,
    @Query('limit') limit: number = 10,
  ) {
    const result = await this.bookingsService.getUserBookings(
      user._id,
      page,
      limit,
    );
    return ResponseUtil.paginated(
      result.bookings,
      result.total,
      page,
      limit,
      'Bookings fetched',
    );
  }

  // GET /api/v1/bookings/:bookingId
  @Get(':bookingId')
  async getBooking(
    @Param('bookingId') bookingId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    const booking = await this.bookingsService.getBookingById(
      bookingId,
      user._id,
    );
    return ResponseUtil.success(booking, 'Booking fetched');
  }

  // PUT /api/v1/bookings/:bookingId/cancel
  @Put(':bookingId/cancel')
  @HttpCode(HttpStatus.OK)
  async cancelBooking(
    @Param('bookingId') bookingId: string,
    @Body() dto: CancelBookingDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    const booking = await this.bookingsService.cancelBooking(
      bookingId,
      user._id,
      dto,
    );
    return ResponseUtil.success(booking, 'Booking cancelled');
  }

  // ─── Admin Routes ──────────────────────────────────────────────────────────

  // GET /api/v1/bookings/admin/all
  @Get('admin/all')
  @UseGuards(RolesGuard)
  @Roles(UserRole.ADMIN, UserRole.SUPER_ADMIN)
  async getAllBookings(
    @Query('page') page: number = 1,
    @Query('limit') limit: number = 20,
    @Query('status') status?: string,
  ) {
    const result = await this.bookingsService.getAllBookings(
      page,
      limit,
      status,
    );
    return ResponseUtil.paginated(result.bookings, result.total, page, limit);
  }
}
