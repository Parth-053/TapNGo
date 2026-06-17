import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Strategy } from 'passport-custom';
import { Request } from 'express';
import { getAuth, type DecodedIdToken } from 'firebase-admin/auth';
import { User, UserDocument } from '../../users/schemas/user.schema';

function extractBearerToken(request: Request): string {
  const authHeader = request.headers.authorization;

  if (!authHeader?.startsWith('Bearer ')) {
    throw new UnauthorizedException('Missing Firebase token');
  }

  const token = authHeader.split(' ')[1];

  if (!token) {
    throw new UnauthorizedException('Missing Firebase token');
  }

  return token;
}

@Injectable()
export class FirebaseStrategy extends PassportStrategy(Strategy, 'firebase') {
  constructor(@InjectModel(User.name) private userModel: Model<UserDocument>) {
    super();
  }

  async validate(request: Request): Promise<UserDocument> {
    const token = extractBearerToken(request);

    let payload: DecodedIdToken;

    try {
      payload = await getAuth().verifyIdToken(token);
    } catch {
      throw new UnauthorizedException('Invalid or expired Firebase token');
    }

    const user = await this.userModel
      .findOne({ firebaseUid: payload.uid })
      .exec();

    if (!user) {
      throw new UnauthorizedException('User not registered');
    }

    return user;
  }
}
