import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { AdminService } from './admin.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles, UserRole } from '../../common/decorators/roles.decorator';
import { ResponseUtil } from '../../common/utils/response.util';

@Controller('admin')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.ADMIN, UserRole.SUPER_ADMIN)
export class AdminController {
  constructor(private readonly adminService: AdminService) {}

  // GET /api/v1/admin/dashboard
  @Get('dashboard')
  async getDashboard() {
    const stats = await this.adminService.getDashboardStats();
    return ResponseUtil.success(stats, 'Dashboard stats fetched');
  }

  // GET /api/v1/admin/revenue/trend?days=7
  @Get('revenue/trend')
  async getRevenueTrend(@Query('days') days: number = 7) {
    const trend = await this.adminService.getRevenueTrend(days);
    return ResponseUtil.success(trend, 'Revenue trend fetched');
  }

  // GET /api/v1/admin/users?page=1&limit=20&search=xxx
  @Get('users')
  async getAllUsers(
    @Query('page') page: number = 1,
    @Query('limit') limit: number = 20,
    @Query('search') search?: string,
  ) {
    const result = await this.adminService.getAllUsers(page, limit, search);
    return ResponseUtil.paginated(result.users, result.total, page, limit);
  }

  // GET /api/v1/admin/bookings?page=1&status=confirmed&startDate=xxx
  @Get('bookings')
  async getAllBookings(
    @Query('page') page: number = 1,
    @Query('limit') limit: number = 20,
    @Query('status') status?: string,
    @Query('startDate') startDate?: string,
    @Query('endDate') endDate?: string,
  ) {
    const result = await this.adminService.getAllBookings(page, limit, {
      status,
      startDate,
      endDate,
    });
    return ResponseUtil.paginated(result.bookings, result.total, page, limit);
  }

  // GET /api/v1/admin/commissions?month=2024-01
  @Get('commissions')
  async getCommissions(@Query('month') month?: string) {
    const report = await this.adminService.getCommissionReport(month);
    return ResponseUtil.success(report, 'Commission report fetched');
  }
}
