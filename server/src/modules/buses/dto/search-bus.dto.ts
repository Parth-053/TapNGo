import {
  IsString,
  IsNotEmpty,
  IsOptional,
  IsNumber,
  IsDateString,
} from 'class-validator';

export class SearchBusDto {
  @IsString()
  @IsNotEmpty()
  source!: string;

  @IsString()
  @IsNotEmpty()
  destination!: string;

  @IsDateString()
  travelDate!: string; // YYYY-MM-DD

  @IsOptional()
  @IsString()
  busType?: string;

  @IsOptional()
  @IsNumber()
  maxFare?: number;

  @IsOptional()
  @IsString()
  timePreference?: string; // 'morning' | 'afternoon' | 'evening' | 'night'
}
