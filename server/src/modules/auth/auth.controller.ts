import {
  Controller,
  Post,
  Body,
  HttpCode,
  HttpStatus,
  UseGuards,
  Get,
} from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { AuthService } from './auth.service';
import {
  FirebaseLoginDto,
  OtpVerifyDto,
  RefreshTokenDto,
} from './dto/auth.dto';
import { JwtAuthGuard } from './guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { ResponseUtil } from '../../common/utils/response.util';

type AuthenticatedUser = {
  _id: string;
  firebaseUid?: string;
  email: string;
  name: string;
  role: string;
};

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post('firebase-login')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { ttl: 60000, limit: 10 } })
  async firebaseLogin(@Body() dto: FirebaseLoginDto) {
    const result = await this.authService.firebaseLogin(dto);
    return ResponseUtil.success(result, 'Login successful');
  }

  @Post('otp-verify')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { ttl: 60000, limit: 5 } })
  async otpVerify(@Body() dto: OtpVerifyDto) {
    const result = await this.authService.otpVerify(dto);
    return ResponseUtil.success(result, 'OTP verified successfully');
  }

  @Post('refresh-token')
  @HttpCode(HttpStatus.OK)
  async refreshToken(@Body() dto: RefreshTokenDto) {
    const result = await this.authService.refreshToken(dto.refreshToken);
    return ResponseUtil.success(result, 'Token refreshed');
  }

  @Get('me')
  @UseGuards(JwtAuthGuard)
  getMe(@CurrentUser() user: AuthenticatedUser) {
    return ResponseUtil.success(user, 'User fetched');
  }
}
