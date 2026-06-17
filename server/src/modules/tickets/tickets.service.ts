import { Injectable, Logger } from '@nestjs/common';
import PDFDocument from 'pdfkit';
import QRCode from 'qrcode';
import * as fs from 'fs';
import * as path from 'path';
import dayjs from 'dayjs';
import { BookingDocument } from '../bookings/schemas/booking.schema';

// Helper interface to satisfy strict TypeScript and ESLint rules
interface PDFDocView {
  fontSize(size: number): PDFDocView;
  font(font: string): PDFDocView;
  fillColor(color: string): PDFDocView;
  text(text: string, x: number, y: number, options?: unknown): PDFDocView;
  save(): PDFDocView;
  moveTo(x: number, y: number): PDFDocView;
  lineTo(x: number, y: number): PDFDocView;
  strokeColor(color: string): PDFDocView;
  lineWidth(width: number): PDFDocView;
  stroke(): PDFDocView;
  restore(): PDFDocView;
}

@Injectable()
export class TicketsService {
  private readonly logger = new Logger(TicketsService.name);
  private readonly ticketsDir = path.join(process.cwd(), 'uploads', 'tickets');

  constructor() {
    // Create tickets directory if not exists
    if (!fs.existsSync(this.ticketsDir)) {
      fs.mkdirSync(this.ticketsDir, { recursive: true });
    }
  }

  // ─── Generate Ticket PDF + QR Code ───────────────────────────────────────
  async generateTicket(
    booking: BookingDocument,
  ): Promise<{ ticketUrl: string; qrCode: string }> {
    this.logger.log(`Generating ticket for booking: ${booking.bookingId}`);

    try {
      // 1. Generate QR Code
      const qrData = JSON.stringify({
        bookingId: booking.bookingId,
        route: `${booking.route.source} → ${booking.route.destination}`,
        date: dayjs(booking.route.travelDate).format('DD MMM YYYY'),
        seats: booking.passengers.map((p) => p.seatNumber).join(', '),
      });

      const qrCodeBase64 = await QRCode.toDataURL(qrData, {
        width: 200,
        margin: 2,
        color: { dark: '#6C63FF', light: '#FFFFFF' },
      });

      // 2. Generate PDF
      const fileName = `ticket_${booking.bookingId}_${Date.now()}.pdf`;
      const filePath = path.join(this.ticketsDir, fileName);

      await this.generatePDF(booking, qrCodeBase64, filePath);

      // 3. Return local path (in production: upload to Cloudinary/S3)
      const ticketUrl = `/uploads/tickets/${fileName}`;

      this.logger.log(`Ticket generated: ${ticketUrl}`);
      return { ticketUrl, qrCode: qrCodeBase64 };
    } catch (error) {
      this.logger.error('Ticket generation failed', error);
      throw error;
    }
  }

  // ─── PDF Generation using PDFKit ──────────────────────────────────────────
  private generatePDF(
    booking: BookingDocument,
    qrCodeBase64: string,
    outputPath: string,
  ): Promise<void> {
    return new Promise((resolve, reject) => {
      const doc = new PDFDocument({ size: 'A4', margin: 50 });
      const stream = fs.createWriteStream(outputPath);

      doc.pipe(stream);

      // ── Header ────────────────────────────────────────────────────────────
      doc.rect(0, 0, doc.page.width, 120).fill('#6C63FF');

      doc
        .fillColor('white')
        .fontSize(28)
        .font('Helvetica-Bold')
        .text('YatraAI', 50, 30);

      doc
        .fontSize(11)
        .font('Helvetica')
        .text('AI-Powered Bus Booking Platform', 50, 65);

      doc
        .fontSize(12)
        .font('Helvetica-Bold')
        .text(`Booking ID: ${booking.bookingId}`, 50, 88);

      // Status badge
      doc.rect(doc.page.width - 160, 38, 110, 26).fill('#00E676');

      doc
        .fillColor('#000000')
        .fontSize(11)
        .font('Helvetica-Bold')
        .text('✓  CONFIRMED', doc.page.width - 155, 45);

      // ── Route Section ─────────────────────────────────────────────────────
      doc.y = 145;
      doc.fillColor('#1A1A2E');

      const centerX = doc.page.width / 2;
      const routeY = 150;

      // Source
      doc
        .fontSize(24)
        .font('Helvetica-Bold')
        .fillColor('#1A1A2E')
        .text(booking.route.source, 50, routeY, {
          width: 180,
          align: 'left',
        });

      doc
        .fontSize(10)
        .font('Helvetica')
        .fillColor('#888888')
        .text('DEPARTURE', 50, routeY + 32, {
          width: 180,
          align: 'left',
        });

      doc
        .fontSize(16)
        .font('Helvetica-Bold')
        .fillColor('#6C63FF')
        .text(booking.route.departureTime, 50, routeY + 50, {
          width: 180,
          align: 'left',
        });

      // Arrow & Duration
      doc
        .fontSize(20)
        .fillColor('#6C63FF')
        .text('→', centerX - 20, routeY + 10);

      doc
        .fontSize(9)
        .fillColor('#888888')
        .font('Helvetica')
        .text(booking.route.duration, centerX - 30, routeY + 38, {
          width: 60,
          align: 'center',
        });

      // Destination
      doc
        .fontSize(24)
        .font('Helvetica-Bold')
        .fillColor('#1A1A2E')
        .text(booking.route.destination, doc.page.width - 230, routeY, {
          width: 180,
          align: 'right',
        });

      doc
        .fontSize(10)
        .font('Helvetica')
        .fillColor('#888888')
        .text('ARRIVAL', doc.page.width - 230, routeY + 32, {
          width: 180,
          align: 'right',
        });

      doc
        .fontSize(16)
        .font('Helvetica-Bold')
        .fillColor('#6C63FF')
        .text(booking.route.arrivalTime, doc.page.width - 230, routeY + 50, {
          width: 180,
          align: 'right',
        });

      // Dashed divider
      doc.y = 240;
      this.drawDashedLine(doc, 50, 240, doc.page.width - 50);

      // ── Journey Details ───────────────────────────────────────────────────
      doc.y = 260;
      this.addDetailRow(
        doc,
        'Travel Date',
        dayjs(booking.route.travelDate).format('DD MMM YYYY (ddd)'),
        50,
        260,
      );
      this.addDetailRow(doc, 'Bus Name', booking.busName, 300, 260);
      this.addDetailRow(doc, 'Bus Type', booking.busType, 50, 295);
      this.addDetailRow(doc, 'Operator', booking.operatorName, 300, 295);
      this.addDetailRow(doc, 'Boarding', booking.route.boardingPoint, 50, 330);
      this.addDetailRow(doc, 'Dropping', booking.route.droppingPoint, 300, 330);

      // ── Passengers ────────────────────────────────────────────────────────
      this.drawDashedLine(doc, 50, 370, doc.page.width - 50);

      doc
        .fontSize(10)
        .font('Helvetica-Bold')
        .fillColor('#888888')
        .text('PASSENGERS', 50, 385);

      let passengerY = 405;
      booking.passengers.forEach((p, idx) => {
        doc
          .fontSize(13)
          .font('Helvetica-Bold')
          .fillColor('#1A1A2E')
          .text(`${idx + 1}. ${p.name}`, 50, passengerY);

        doc
          .fontSize(11)
          .font('Helvetica')
          .fillColor('#666666')
          .text(
            `Age: ${p.age} | ${p.gender === 'M' ? 'Male' : p.gender === 'F' ? 'Female' : 'Other'}`,
            200,
            passengerY,
          );

        // Seat badge
        doc.rect(doc.page.width - 130, passengerY - 3, 80, 22).fill('#6C63FF');

        doc
          .fontSize(11)
          .font('Helvetica-Bold')
          .fillColor('white')
          .text(`Seat ${p.seatNumber}`, doc.page.width - 128, passengerY + 2);

        passengerY += 35;
      });

      // ── Fare Breakdown ────────────────────────────────────────────────────
      const fareY = passengerY + 15;
      doc.rect(50, fareY, doc.page.width - 100, 80).fill('#F8F7FF');

      doc
        .fontSize(10)
        .font('Helvetica')
        .fillColor('#666666')
        .text('Bus Fare:', 70, fareY + 12)
        .text(
          `₹${booking.payment.providerFare}`,
          doc.page.width - 130,
          fareY + 12,
        );

      doc
        .text('Platform Fee:', 70, fareY + 32)
        .text(
          `₹${booking.payment.platformFee}`,
          doc.page.width - 130,
          fareY + 32,
        );

      doc
        .fontSize(13)
        .font('Helvetica-Bold')
        .fillColor('#1A1A2E')
        .text('Total Paid:', 70, fareY + 55)
        .text(
          `₹${booking.payment.totalAmount}`,
          doc.page.width - 130,
          fareY + 55,
        );

      // ── QR Code ───────────────────────────────────────────────────────────
      const qrY = fareY + 100;
      const qrBuffer = Buffer.from(qrCodeBase64.split(',')[1], 'base64');
      doc.image(qrBuffer, doc.page.width / 2 - 60, qrY, {
        width: 120,
        height: 120,
      });

      doc
        .fontSize(9)
        .font('Helvetica')
        .fillColor('#AAAAAA')
        .text('Scan at boarding point for verification', 50, qrY + 128, {
          align: 'center',
          width: doc.page.width - 100,
        });

      // ── Footer ────────────────────────────────────────────────────────────
      const footerY = doc.page.height - 60;
      doc.rect(0, footerY, doc.page.width, 60).fill('#1A1A2E');

      doc
        .fontSize(10)
        .font('Helvetica')
        .fillColor('white')
        .text('Booked via YatraAI | support@yatraai.com', 50, footerY + 15, {
          align: 'center',
          width: doc.page.width - 100,
        });

      doc
        .fontSize(9)
        .fillColor('#AAAAAA')
        .text(
          'Computer generated ticket. No signature required.',
          50,
          footerY + 35,
          {
            align: 'center',
            width: doc.page.width - 100,
          },
        );

      doc.end();

      stream.on('finish', resolve);
      stream.on('error', reject);
    });
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────
  private addDetailRow(
    doc: PDFDocView,
    label: string,
    value: string,
    x: number,
    y: number,
  ) {
    doc
      .fontSize(9)
      .font('Helvetica')
      .fillColor('#AAAAAA')
      .text(label.toUpperCase(), x, y);
    doc
      .fontSize(12)
      .font('Helvetica-Bold')
      .fillColor('#1A1A2E')
      .text(value || 'N/A', x, y + 14);
  }

  private drawDashedLine(doc: PDFDocView, x1: number, y: number, x2: number) {
    doc.save();
    doc.moveTo(x1, y);
    const dashLength = 6;
    const gapLength = 4;
    let x = x1;
    while (x < x2) {
      doc.lineTo(Math.min(x + dashLength, x2), y);
      x += dashLength + gapLength;
      if (x < x2) doc.moveTo(x, y);
    }
    doc.strokeColor('#E0E0E0').lineWidth(1).stroke();
    doc.restore();
  }

  // ─── Get ticket file path for download ────────────────────────────────────
  getTicketPath(fileName: string): string {
    return path.join(this.ticketsDir, fileName);
  }
}
