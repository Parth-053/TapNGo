import { Injectable, UnauthorizedException, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { JwtService, type JwtSignOptions } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { getAuth, type DecodedIdToken } from 'firebase-admin/auth';
import { User, UserDocument, UserRole } from '../users/schemas/user.schema';
import { FirebaseLoginDto, OtpVerifyDto } from './dto/auth.dto';
import { initializeFirebase } from '../../config/firebase.config';

type JwtPayload = {
  sub: string;
  email: string;
  role: UserRole;
};

type JwtExpiresIn = NonNullable<JwtSignOptions['expiresIn']>;

type TokenPair = {
  accessToken: string;
  refreshToken: string;
};

function getStringClaim(
  token: DecodedIdToken,
  key: string,
): string | undefined {
  const claims = token as unknown as Record<string, unknown>;
  const value = claims[key];

  return typeof value === 'string' ? value : undefined;
}

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    @InjectModel(User.name) private userModel: Model<UserDocument>,
    private jwtService: JwtService,
    private configService: ConfigService,
  ) {
    initializeFirebase(configService);
  }

  async firebaseLogin(dto: FirebaseLoginDto) {
    let decodedToken: DecodedIdToken;

    try {
      decodedToken = await getAuth().verifyIdToken(dto.idToken);
    } catch (error) {
      const message =
        error instanceof Error ? error.message : 'Unknown Firebase error';
      const stack = error instanceof Error ? error.stack : undefined;

      this.logger.error(
        `Firebase token verification failed: ${message}`,
        stack,
      );

      throw new UnauthorizedException('Invalid Firebase token');
    }

    const { uid, email, picture, phone_number: phoneNumber } = decodedToken;
    const displayName = getStringClaim(decodedToken, 'name') ?? 'YatraAI User';

    let user = await this.userModel.findOne({ firebaseUid: uid }).exec();

    if (!user) {
      user = await this.userModel.create({
        firebaseUid: uid,
        email: email ?? `${uid}@yatraai.temp`,
        name: displayName,
        phone: phoneNumber ?? null,
        photoUrl: picture ?? null,
        role: UserRole.USER,
        isActive: true,
        isVerified: Boolean(email || phoneNumber),
        lastLoginAt: new Date(),
      });

      this.logger.log(`New user registered: ${user.email}`);
    } else {
      user.lastLoginAt = new Date();
      await user.save();
    }

    const tokens = await this.generateTokens(user);

    return {
      user: {
        _id: String(user._id),
        name: user.name,
        email: user.email,
        phone: user.phone,
        photoUrl: user.photoUrl,
        role: user.role,
        isNewUser: !user.totalBookings,
      },
      ...tokens,
    };
  }

  async otpVerify(dto: OtpVerifyDto) {
    return this.firebaseLogin({ idToken: dto.idToken });
  }

  async refreshToken(refreshToken: string): Promise<TokenPair> {
    try {
      const payload = this.jwtService.verify<JwtPayload>(refreshToken, {
        secret: this.configService.getOrThrow<string>('JWT_REFRESH_SECRET'),
      });

      const user = await this.userModel.findById(payload.sub).exec();

      if (!user || !user.isActive) {
        throw new UnauthorizedException('User not found');
      }

      return this.generateTokens(user);
    } catch {
      throw new UnauthorizedException('Invalid refresh token');
    }
  }

  private async generateTokens(user: UserDocument): Promise<TokenPair> {
    const payload: JwtPayload = {
      sub: String(user._id),
      email: user.email,
      role: user.role,
    };

    const [accessToken, refreshToken] = await Promise.all([
      this.jwtService.signAsync(payload, {
        secret: this.configService.getOrThrow<string>('JWT_SECRET'),
        expiresIn: this.getJwtExpiresIn('JWT_EXPIRES_IN', '7d'),
      }),
      this.jwtService.signAsync(payload, {
        secret: this.configService.getOrThrow<string>('JWT_REFRESH_SECRET'),
        expiresIn: this.getJwtExpiresIn('JWT_REFRESH_EXPIRES_IN', '30d'),
      }),
    ]);

    return { accessToken, refreshToken };
  }

  private getJwtExpiresIn(key: string, fallback: JwtExpiresIn): JwtExpiresIn {
    return this.configService.get<JwtExpiresIn>(key) ?? fallback;
  }
}
