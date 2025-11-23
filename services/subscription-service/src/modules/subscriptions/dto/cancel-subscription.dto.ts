import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsBoolean, IsOptional, IsString, MaxLength } from 'class-validator';

export class CancelSubscriptionDto {
  @ApiPropertyOptional({
    description: 'Cancel immediately or at period end',
    default: false,
  })
  @IsBoolean()
  @IsOptional()
  cancelImmediately?: boolean;

  @ApiPropertyOptional({ description: 'Reason for cancellation' })
  @IsString()
  @MaxLength(500)
  @IsOptional()
  cancellationReason?: string;
}

export class PauseSubscriptionDto {
  @ApiProperty({ description: 'Reason for pausing' })
  @IsString()
  @MaxLength(500)
  @IsOptional()
  reason?: string;
}

export class ResumeSubscriptionDto {
  @ApiProperty({ description: 'Resume immediately or at next billing cycle' })
  @IsBoolean()
  @IsOptional()
  resumeImmediately?: boolean;
}
