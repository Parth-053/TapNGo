import dayjs from 'dayjs';
import customParseFormat from 'dayjs/plugin/customParseFormat';

dayjs.extend(customParseFormat);

export class DateUtil {
  static today(): string {
    return dayjs().format('YYYY-MM-DD');
  }

  static tomorrow(): string {
    return dayjs().add(1, 'day').format('YYYY-MM-DD');
  }

  static format(date: Date | string, dateFormat = 'DD MMM YYYY'): string {
    return dayjs(date).format(dateFormat);
  }

  static isValidDate(dateString: string): boolean {
    return dayjs(dateString, 'YYYY-MM-DD', true).isValid();
  }

  static isFuture(date: Date | string): boolean {
    return dayjs(date).isAfter(dayjs());
  }

  static isPast(date: Date | string): boolean {
    return dayjs(date).isBefore(dayjs());
  }

  static hoursDiff(from: Date, to: Date): number {
    return dayjs(to).diff(dayjs(from), 'hour');
  }

  static addMinutes(date: Date, minutes: number): Date {
    return dayjs(date).add(minutes, 'minute').toDate();
  }

  static startOfDay(date?: Date): Date {
    return dayjs(date).startOf('day').toDate();
  }

  static endOfDay(date?: Date): Date {
    return dayjs(date).endOf('day').toDate();
  }
}
