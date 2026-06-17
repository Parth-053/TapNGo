import {
  Controller,
  Post,
  Get,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { IsString, IsNotEmpty, IsOptional } from 'class-validator';
import { ChatService } from './chat.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { ResponseUtil } from '../../common/utils/response.util';

export interface AuthenticatedUser {
  _id: string;
  email?: string;
  role?: string;
}

class SendMessageDto {
  @IsString()
  @IsNotEmpty()
  message!: string;

  @IsOptional()
  @IsString()
  sessionId?: string;
}

@Controller('chat')
@UseGuards(JwtAuthGuard)
export class ChatController {
  constructor(private readonly chatService: ChatService) {}

  // POST /api/v1/chat/message — Main chat endpoint for Flutter
  @Post('message')
  async sendMessage(
    @Body() dto: SendMessageDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    const result = await this.chatService.sendMessage(
      user._id,
      dto.message,
      dto.sessionId,
    );
    return ResponseUtil.success(result, 'Message processed');
  }

  // GET /api/v1/chat/history
  @Get('history')
  async getHistory(
    @CurrentUser() user: AuthenticatedUser,
    @Query('sessionId') sessionId?: string,
  ) {
    const history = await this.chatService.getHistory(user._id, sessionId);
    return ResponseUtil.success(history, 'Chat history fetched');
  }

  // DELETE /api/v1/chat/history/:sessionId
  @Delete('history/:sessionId')
  async deleteSession(
    @Param('sessionId') sessionId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    await this.chatService.deleteSession(user._id, sessionId);
    return ResponseUtil.success(null, 'Chat session deleted');
  }

  // GET /api/v1/chat/suggestions — Suggested prompts for new users
  @Get('suggestions')
  getSuggestions() {
    const suggestions = this.chatService.getSuggestedPrompts();
    return ResponseUtil.success(suggestions, 'Suggestions fetched');
  }
}
