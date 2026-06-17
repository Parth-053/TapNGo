import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as nodemailer from 'nodemailer';
import dayjs from 'dayjs';

// Helper interface to strongly type the booking object and remove 'any'
export interface NotificationBooking {
  bookingId: string;
  contactEmail: string;
  busName: string;
  busType: string;
  operatorName: string;
  route: {
    source: string;
    destination: string;
    duration: string;
    departureTime: string;
    arrivalTime: string;
    travelDate: string | Date;
    boardingPoint?: string;
  };
  passengers: {
    name: string;
    age: number;
    gender: string;
    seatNumber: string;
  }[];
  payment: {
    providerFare: number;
    platformFee: number;
    totalAmount: number;
  };
  refundAmount?: number;
  cancellationReason?: string;
}

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);
  private transporter: nodemailer.Transporter;

  constructor(private configService: ConfigService) {
    this.transporter = nodemailer.createTransport({
      host: configService.get<string>('SMTP_HOST', 'smtp.gmail.com'),
      port: configService.get<number>('SMTP_PORT', 587),
      secure: false,
      auth: {
        user: configService.get<string>('SMTP_USER'),
        pass: configService.get<string>('SMTP_PASS'),
      },
    });
  }

  // ─── Booking Confirmation Email ───────────────────────────────────────────
  async sendBookingConfirmation(
    booking: NotificationBooking,
    ticketUrl: string,
  ): Promise<void> {
    try {
      const passengerList = booking.passengers
        .map(
          (p) =>
            `<tr>
              <td style="padding:8px;border-bottom:1px solid #eee">${p.name}</td>
              <td style="padding:8px;border-bottom:1px solid #eee">${p.age} | ${p.gender}</td>
              <td style="padding:8px;border-bottom:1px solid #eee;color:#6C63FF;font-weight:bold">Seat ${p.seatNumber}</td>
            </tr>`,
        )
        .join('');

      await this.sendEmail({
        to: booking.contactEmail,
        subject: `✅ Booking Confirmed - ${booking.bookingId} | YatraAI`,
        html: `
          <div style="font-family:Arial,sans-serif;max-width:600px;margin:0 auto">
            <div style="background:linear-gradient(135deg,#6C63FF,#4ECDC4);padding:30px;border-radius:12px 12px 0 0;text-align:center">
              <h1 style="color:white;margin:0">🚌 YatraAI</h1>
              <p style="color:rgba(255,255,255,0.85);margin-top:8px">Your booking is confirmed!</p>
            </div>
            
            <div style="background:#fff;padding:30px;border:1px solid #eee;border-top:none;border-radius:0 0 12px 12px">
              <div style="background:#E8F5E9;border-left:4px solid #4CAF50;padding:12px 16px;border-radius:4px;margin-bottom:24px">
                <strong style="color:#2E7D32">✓ Booking ID: ${booking.bookingId}</strong>
              </div>
              
              <h3 style="color:#1A1A2E;margin-bottom:16px">Journey Details</h3>
              <table style="width:100%;border-collapse:collapse;background:#FAFAFA;border-radius:8px">
                <tr>
                  <td style="padding:12px;font-weight:bold;color:#6C63FF;font-size:20px">${booking.route.source}</td>
                  <td style="padding:12px;text-align:center;color:#888">→<br><small>${booking.route.duration}</small></td>
                  <td style="padding:12px;font-weight:bold;color:#6C63FF;font-size:20px;text-align:right">${booking.route.destination}</td>
                </tr>
                <tr>
                  <td style="padding:8px 12px;font-size:18px;font-weight:bold">${booking.route.departureTime}</td>
                  <td></td>
                  <td style="padding:8px 12px;font-size:18px;font-weight:bold;text-align:right">${booking.route.arrivalTime}</td>
                </tr>
              </table>
              
              <table style="width:100%;margin-top:16px">
                <tr>
                  <td><strong>Date:</strong> ${dayjs(booking.route.travelDate).format('DD MMM YYYY (ddd)')}</td>
                  <td><strong>Bus:</strong> ${booking.busName}</td>
                </tr>
                <tr style="margin-top:8px">
                  <td><strong>Type:</strong> ${booking.busType}</td>
                  <td><strong>Operator:</strong> ${booking.operatorName}</td>
                </tr>
              </table>
              
              <h3 style="color:#1A1A2E;margin:24px 0 12px">Passengers</h3>
              <table style="width:100%;border-collapse:collapse">
                <thead>
                  <tr style="background:#F5F5F5">
                    <th style="padding:8px;text-align:left;font-size:11px;color:#888;text-transform:uppercase">Name</th>
                    <th style="padding:8px;text-align:left;font-size:11px;color:#888;text-transform:uppercase">Age | Gender</th>
                    <th style="padding:8px;text-align:left;font-size:11px;color:#888;text-transform:uppercase">Seat</th>
                  </tr>
                </thead>
                <tbody>${passengerList}</tbody>
              </table>
              
              <div style="background:#F8F7FF;border-radius:8px;padding:16px;margin-top:24px">
                <div style="display:flex;justify-content:space-between;margin-bottom:8px">
                  <span style="color:#666">Bus Fare</span>
                  <span>₹${booking.payment.providerFare}</span>
                </div>
                <div style="display:flex;justify-content:space-between;margin-bottom:8px">
                  <span style="color:#666">Platform Fee</span>
                  <span>₹${booking.payment.platformFee}</span>
                </div>
                <div style="display:flex;justify-content:space-between;font-weight:bold;font-size:16px;border-top:1px solid #E0E0E0;padding-top:8px">
                  <span>Total Paid</span>
                  <span style="color:#6C63FF">₹${booking.payment.totalAmount}</span>
                </div>
              </div>

              <div style="text-align:center;margin-top:30px;">
                <a href="${ticketUrl}" style="background:#6C63FF;color:white;text-decoration:none;padding:12px 24px;border-radius:6px;font-weight:bold;display:inline-block">Download Ticket</a>
              </div>
              
              <p style="color:#888;font-size:12px;margin-top:24px;text-align:center">
                Need help? Contact us at <a href="mailto:support@yatraai.com" style="color:#6C63FF">support@yatraai.com</a>
              </p>
            </div>
          </div>
        `,
      });

      this.logger.log(`Booking confirmation sent to ${booking.contactEmail}`);
    } catch (error) {
      this.logger.error('Failed to send booking confirmation email', error);
      // Don't throw — notification failure shouldn't break booking
    }
  }

  // ─── Booking Cancellation Email ───────────────────────────────────────────
  async sendCancellationEmail(booking: NotificationBooking): Promise<void> {
    try {
      await this.sendEmail({
        to: booking.contactEmail,
        subject: `❌ Booking Cancelled - ${booking.bookingId} | YatraAI`,
        html: `
          <div style="font-family:Arial,sans-serif;max-width:600px;margin:0 auto;padding:30px">
            <h2>Booking Cancelled</h2>
            <p>Your booking <strong>${booking.bookingId}</strong> has been cancelled.</p>
            ${
              booking.refundAmount && booking.refundAmount > 0
                ? `<p style="color:#4CAF50">Refund of <strong>₹${booking.refundAmount}</strong> will be processed in 5-7 business days.</p>`
                : `<p style="color:#F44336">No refund applicable as per cancellation policy.</p>`
            }
            <p>Reason: ${booking.cancellationReason || 'User request'}</p>
          </div>
        `,
      });
    } catch (error) {
      this.logger.error('Failed to send cancellation email', error);
    }
  }

  // ─── Trip Reminder Email (24h before travel) ──────────────────────────────
  async sendTripReminder(booking: NotificationBooking): Promise<void> {
    try {
      await this.sendEmail({
        to: booking.contactEmail,
        subject: `⏰ Trip Tomorrow! ${booking.route.source} → ${booking.route.destination} | YatraAI`,
        html: `
          <div style="font-family:Arial,sans-serif;max-width:600px;margin:0 auto;padding:30px">
            <h2>🚌 Your trip is tomorrow!</h2>
            <p><strong>${booking.route.source} → ${booking.route.destination}</strong></p>
            <p>Departure: <strong>${booking.route.departureTime}</strong></p>
            <p>Boarding: <strong>${booking.route.boardingPoint || 'Main Bus Stand'}</strong></p>
            <p>Seats: <strong>${booking.passengers.map((p) => p.seatNumber).join(', ')}</strong></p>
            <p style="color:#888;font-size:12px">Have a safe journey! 🙏</p>
          </div>
        `,
      });
    } catch (error) {
      this.logger.error('Failed to send trip reminder', error);
    }
  }

  // ─── Generic Email Sender ─────────────────────────────────────────────────
  private async sendEmail(options: {
    to: string;
    subject: string;
    html: string;
  }): Promise<void> {
    const fromEmail = this.configService.get<string>(
      'EMAIL_FROM',
      'noreply@yatraai.com',
    );

    if (!this.configService.get<string>('SMTP_USER')) {
      this.logger.warn('SMTP not configured. Email not sent (dev mode).');
      this.logger.debug(
        `[DEV EMAIL] To: ${options.to} | Subject: ${options.subject}`,
      );
      return;
    }

    await this.transporter.sendMail({
      from: `"YatraAI" <${fromEmail}>`,
      to: options.to,
      subject: options.subject,
      html: options.html,
    });
  }
}
