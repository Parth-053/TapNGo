import { Controller, Post, Body, UseGuards } from '@nestjs/common';
import { IsString, IsNotEmpty, IsArray, IsOptional } from 'class-validator';
import { AiService, ChatMessage } from './ai.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { ResponseUtil } from '../../common/utils/response.util';

export interface AuthenticatedUser {
  _id: string;
  email?: string;
  role?: string;
}

class ChatDto {
  @IsString()
  @IsNotEmpty()
  message!: string;

  @IsOptional()
  @IsArray()
  history?: ChatMessage[];

  @IsOptional()
  @IsString()
  sessionId?: string;
}

@Controller('ai')
@UseGuards(JwtAuthGuard)
export class AiController {
  constructor(private readonly aiService: AiService) {}

  // POST /api/v1/ai/chat
  // Main AI chat endpoint — Flutter sends user message here
  @Post('chat')
  async chat(@Body() dto: ChatDto, @CurrentUser() user: AuthenticatedUser) {
    const response = await this.aiService.processMessage(
      dto.message,
      dto.history || [],
      user._id,
    );
    return ResponseUtil.success(response, 'AI response generated');
  }
}
