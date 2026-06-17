import { Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, FilterQuery } from 'mongoose';
import dayjs from 'dayjs';
import { User, UserDocument } from '../users/schemas/user.schema';
import { Booking, BookingDocument } from '../bookings/schemas/booking.schema';
import { Payment, PaymentDocument } from '../payments/schemas/payment.schema';

interface AggregationResult {
  totalRevenue?: number;
  totalCommission?: number;
  total?: number;
}

interface StatusAggregation {
  _id: string;
  count: number;
}

interface RouteAggregation {
  _id: { source: string; destination: string };
  count: number;
  revenue: number;
}

interface TrendAggregation {
  _id: string;
  revenue: number;
  commission: number;
  bookings: number;
}

// Added to replace <any> in getCommissionReport
interface CommissionAggregation {
  _id: null;
  totalCommission: number;
  totalRevenue: number;
  totalBookings: number;
  avgCommissionPerBooking: number;
}

@Injectable()
export class AdminService {
  private readonly logger = new Logger(AdminService.name);

  constructor(
    @InjectModel(User.name) private userModel: Model<UserDocument>,
    @InjectModel(Booking.name) private bookingModel: Model<BookingDocument>,
    @InjectModel(Payment.name) private paymentModel: Model<PaymentDocument>,
  ) {}

  // ─── Main Dashboard Stats ─────────────────────────────────────────────────
  async getDashboardStats() {
    const today = dayjs().startOf('day').toDate();
    const thisMonth = dayjs().startOf('month').toDate();
    const lastMonth = dayjs().subtract(1, 'month').startOf('month').toDate();
    const lastMonthEnd = dayjs().subtract(1, 'month').endOf('month').toDate();

    const [
      totalUsers,
      newUsersToday,
      totalBookings,
      bookingsToday,
      revenueStats,
      todayRevenue,
      monthRevenue,
      lastMonthRevenue,
      bookingsByStatus,
      topRoutes,
    ] = await Promise.all([
      // Users
      this.userModel.countDocuments({ role: 'user' }),
      this.userModel.countDocuments({
        role: 'user',
        createdAt: { $gte: today },
      }),

      // Bookings
      this.bookingModel.countDocuments(),
      this.bookingModel.countDocuments({ createdAt: { $gte: today } }),

      // Revenue all time
      this.bookingModel.aggregate<AggregationResult>([
        { $match: { 'payment.paymentStatus': 'paid' } },
        {
          $group: {
            _id: null,
            totalRevenue: { $sum: '$payment.totalAmount' },
            totalCommission: { $sum: '$payment.platformFee' },
          },
        },
      ]),

      // Today's revenue
      this.bookingModel.aggregate<AggregationResult>([
        {
          $match: {
            'payment.paymentStatus': 'paid',
            createdAt: { $gte: today },
          },
        },
        { $group: { _id: null, total: { $sum: '$payment.totalAmount' } } },
      ]),

      // This month revenue
      this.bookingModel.aggregate<AggregationResult>([
        {
          $match: {
            'payment.paymentStatus': 'paid',
            createdAt: { $gte: thisMonth },
          },
        },
        { $group: { _id: null, total: { $sum: '$payment.totalAmount' } } },
      ]),

      // Last month revenue
      this.bookingModel.aggregate<AggregationResult>([
        {
          $match: {
            'payment.paymentStatus': 'paid',
            createdAt: { $gte: lastMonth, $lte: lastMonthEnd },
          },
        },
        { $group: { _id: null, total: { $sum: '$payment.totalAmount' } } },
      ]),

      // Bookings by status
      this.bookingModel.aggregate<StatusAggregation>([
        { $group: { _id: '$status', count: { $sum: 1 } } },
      ]),

      // Top 5 routes
      this.bookingModel.aggregate<RouteAggregation>([
        {
          $group: {
            _id: {
              source: '$route.source',
              destination: '$route.destination',
            },
            count: { $sum: 1 },
            revenue: { $sum: '$payment.totalAmount' },
          },
        },
        { $sort: { count: -1 } },
        { $limit: 5 },
      ]),
    ]);

    const statusMap = bookingsByStatus.reduce(
      (acc: Record<string, number>, s: StatusAggregation) => {
        acc[s._id] = s.count;
        return acc;
      },
      {},
    );

    const thisMonthRev = monthRevenue[0]?.total || 0;
    const lastMonthRev = lastMonthRevenue[0]?.total || 0;
    const revenueGrowth =
      lastMonthRev > 0
        ? (((thisMonthRev - lastMonthRev) / lastMonthRev) * 100).toFixed(1)
        : '100';

    return {
      overview: {
        totalUsers,
        newUsersToday,
        totalBookings,
        bookingsToday,
        totalRevenue: revenueStats[0]?.totalRevenue || 0,
        totalCommission: revenueStats[0]?.totalCommission || 0,
        todayRevenue: todayRevenue[0]?.total || 0,
        monthRevenue: thisMonthRev,
        revenueGrowthPercent: parseFloat(revenueGrowth),
      },
      bookingStatus: {
        confirmed: statusMap['confirmed'] || 0,
        pending: statusMap['pending'] || 0,
        cancelled: statusMap['cancelled'] || 0,
        completed: statusMap['completed'] || 0,
      },
      topRoutes: topRoutes.map((r: RouteAggregation) => ({
        route: `${r._id.source} → ${r._id.destination}`,
        bookings: r.count,
        revenue: r.revenue,
      })),
    };
  }

  // ─── Revenue Trend (last 7 days) ──────────────────────────────────────────
  async getRevenueTrend(days: number = 7) {
    const startDate = dayjs()
      .subtract(days - 1, 'day')
      .startOf('day')
      .toDate();

    const trend = await this.bookingModel.aggregate<TrendAggregation>([
      {
        $match: {
          'payment.paymentStatus': 'paid',
          createdAt: { $gte: startDate },
        },
      },
      {
        $group: {
          _id: {
            $dateToString: { format: '%Y-%m-%d', date: '$createdAt' },
          },
          revenue: { $sum: '$payment.totalAmount' },
          commission: { $sum: '$payment.platformFee' },
          bookings: { $sum: 1 },
        },
      },
      { $sort: { _id: 1 } },
    ]);

    return trend.map((t: TrendAggregation) => ({
      date: t._id,
      revenue: t.revenue,
      commission: t.commission,
      bookings: t.bookings,
    }));
  }

  // ─── All Users (with pagination) ─────────────────────────────────────────
  async getAllUsers(page: number = 1, limit: number = 20, search?: string) {
    const skip = (page - 1) * limit;
    const filter: FilterQuery<UserDocument> = { role: 'user' };

    if (search) {
      filter.$or = [
        { name: { $regex: search, $options: 'i' } },
        { email: { $regex: search, $options: 'i' } },
        { phone: { $regex: search, $options: 'i' } },
      ];
    }

    const [users, total] = await Promise.all([
      this.userModel
        .find(filter)
        .select('-__v')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit),
      this.userModel.countDocuments(filter),
    ]);

    return { users, total, page, limit };
  }

  // ─── All Bookings (with filters) ─────────────────────────────────────────
  async getAllBookings(
    page: number = 1,
    limit: number = 20,
    filters: { status?: string; startDate?: string; endDate?: string } = {},
  ) {
    const skip = (page - 1) * limit;
    const filter: FilterQuery<BookingDocument> = {};

    if (filters.status) filter.status = filters.status;

    if (filters.startDate || filters.endDate) {
      filter.createdAt = {
        ...(filters.startDate && { $gte: new Date(filters.startDate) }),
        ...(filters.endDate && { $lte: new Date(filters.endDate) }),
      };
    }

    const [bookings, total] = await Promise.all([
      this.bookingModel
        .find(filter)
        .populate('userId', 'name email phone')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit),
      this.bookingModel.countDocuments(filter),
    ]);

    return { bookings, total, page, limit };
  }

  // ─── Commission Report ────────────────────────────────────────────────────
  async getCommissionReport(month?: string) {
    const startDate = month
      ? dayjs(month).startOf('month').toDate()
      : dayjs().startOf('month').toDate();
    const endDate = month
      ? dayjs(month).endOf('month').toDate()
      : dayjs().endOf('month').toDate();

    // Replaced <any> with <CommissionAggregation> and removed the eslint-disable comment
    const report = await this.bookingModel.aggregate<CommissionAggregation>([
      {
        $match: {
          'payment.paymentStatus': 'paid',
          createdAt: { $gte: startDate, $lte: endDate },
        },
      },
      {
        $group: {
          _id: null,
          totalCommission: { $sum: '$payment.platformFee' },
          totalRevenue: { $sum: '$payment.totalAmount' },
          totalBookings: { $sum: 1 },
          avgCommissionPerBooking: { $avg: '$payment.platformFee' },
        },
      },
    ]);

    return {
      period: { from: startDate, to: endDate },
      ...(report[0] || {
        totalCommission: 0,
        totalRevenue: 0,
        totalBookings: 0,
        avgCommissionPerBooking: 0,
      }),
    };
  }
}
