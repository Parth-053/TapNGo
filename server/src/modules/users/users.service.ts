import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { User, UserDocument, UserRole } from './schemas/user.schema';
import { UpdateUserDto } from './dto/user.dto';

@Injectable()
export class UsersService {
  constructor(@InjectModel(User.name) private userModel: Model<UserDocument>) {}

  async findById(id: string): Promise<UserDocument> {
    const user = await this.userModel.findById(id).select('-__v');
    if (!user) throw new NotFoundException('User not found');
    return user;
  }

  async findByFirebaseUid(uid: string): Promise<UserDocument> {
    const user = await this.userModel.findOne({ firebaseUid: uid });
    if (!user) throw new NotFoundException('User not found');
    return user;
  }

  async updateProfile(
    userId: string,
    dto: UpdateUserDto,
  ): Promise<UserDocument> {
    const user = await this.userModel
      .findByIdAndUpdate(userId, { $set: dto }, { new: true })
      .select('-__v');

    if (!user) throw new NotFoundException('User not found');
    return user;
  }

  async getProfile(userId: string): Promise<UserDocument> {
    return this.findById(userId);
  }

  // Admin: Get all users with pagination
  async getAllUsers(page = 1, limit = 20) {
    const skip = (page - 1) * limit;

    const [users, total] = await Promise.all([
      this.userModel
        .find({ role: UserRole.USER })
        .select('-__v')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit),
      this.userModel.countDocuments({ role: UserRole.USER }),
    ]);

    return { users, total, page, limit };
  }

  async incrementBookingCount(userId: string) {
    return this.userModel.findByIdAndUpdate(userId, {
      $inc: { totalBookings: 1 },
    });
  }
}
