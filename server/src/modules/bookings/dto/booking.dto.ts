import {
  IsString,
  IsNotEmpty,
  IsArray,
  IsNumber,
  IsEmail,
  ValidateNested,
  IsEnum,
  IsOptional,
  Min,
  Max,
} from 'class-validator';
import { Type } from 'class-transformer';

export class PassengerDto {
  @IsString()
  @IsNotEmpty()
  name!: string;

  @IsNumber()
  @Min(1)
  @Max(100)
  age!: number;

  @IsEnum(['M', 'F', 'Other'])
  gender!: 'M' | 'F' | 'Other';

  @IsString()
  @IsNotEmpty()
  seatNumber!: string;

  @IsEnum(['lower', 'upper'])
  deck!: 'lower' | 'upper';

  @IsEnum(['seater', 'sleeper'])
  seatType!: 'seater' | 'sleeper';
}

export class CreateBookingDto {
  @IsString()
  @IsNotEmpty()
  busId!: string;

  @IsString()
  @IsNotEmpty()
  busName!: string;

  @IsString()
  @IsNotEmpty()
  busType!: string;

  @IsString()
  @IsNotEmpty()
  operatorName!: string;

  route!: {
    source: string;
    destination: string;
    travelDate: string;
    departureTime: string;
    arrivalTime: string;
    duration: string;
    boardingPoint: string;
    droppingPoint: string;
  };

  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => PassengerDto)
  passengers!: PassengerDto[];

  @IsNumber()
  providerFare!: number;

  @IsString()
  @IsNotEmpty()
  contactPhone!: string;

  @IsEmail()
  contactEmail!: string;

  @IsOptional()
  @IsString()
  holdToken?: string;
}

export class CancelBookingDto {
  @IsString()
  @IsNotEmpty()
  reason!: string;
}
