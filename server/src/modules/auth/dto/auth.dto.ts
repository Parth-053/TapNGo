import { IsString, IsNotEmpty, IsOptional } from 'class-validator';

export class FirebaseLoginDto {
  @IsString()
  @IsNotEmpty()
  idToken!: string; // Firebase ID Token from Flutter

  @IsOptional()
  @IsString()
  fcmToken?: string; // For push notifications
}

export class OtpSendDto {
  @IsString()
  @IsNotEmpty()
  phone!: string; // Format: +919876543210
}

export class OtpVerifyDto {
  @IsString()
  @IsNotEmpty()
  phone!: string;

  @IsString()
  @IsNotEmpty()
  idToken!: string; // Firebase ID token after OTP verify on client
}

export class RefreshTokenDto {
  @IsString()
  @IsNotEmpty()
  refreshToken!: string;
}
