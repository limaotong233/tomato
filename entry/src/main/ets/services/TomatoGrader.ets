import { TomatoType } from '../model/TomatoTypes';

export interface GradingInput {
  abandoned: boolean;
  isStopwatch?: boolean;
  durationMinutes?: number;
  elapsedSeconds?: number;
}

export function gradeTomato(input: GradingInput): TomatoType | null {
  // 1分钟内放弃 → 不记录（防误触）
  if (input.abandoned && (input.elapsedSeconds || 0) < 60) {
    return null;
  }

  // 放弃 → 烂番茄
  if (input.abandoned) {
    return TomatoType.ROTTEN;
  }

  // 正计时模式：不足5分钟不记录
  if (input.isStopwatch && (input.elapsedSeconds || 0) < 300) {
    return null;
  }

  // 随机分配番茄等级
  const rand = Math.random() * 100;
  if (rand < 10) return TomatoType.GOLDEN;   // 10%金番茄
  if (rand < 35) return TomatoType.BIG;       // 25%大番茄
  return TomatoType.NORMAL;                    // 65%普通番茄
}
