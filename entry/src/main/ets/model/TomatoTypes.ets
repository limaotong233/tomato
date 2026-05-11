// 番茄等级
export enum TomatoType {
  NORMAL = 'normal',
  BIG = 'big',
  GOLDEN = 'golden',
  ROTTEN = 'rotten'
}

// 番茄记录
export interface TomatoRecord {
  id: string;
  type: TomatoType;
  completedAt: number;
  duration: number;
  switchCount: number;
  streak: number;
  abandoned: boolean;
}

// 用户设置
export interface UserSettings {
  mode: 'classic' | 'custom' | 'stopwatch';
  workMinutes: number;
  breakMinutes: number;
  longBreakMinutes: number;
  roundsBeforeLongBreak: number;
}

// 计时器状态
export enum TimerPhase {
  IDLE = 'idle',
  WORK = 'work',
  SHORT_BREAK = 'short_break',
  LONG_BREAK = 'long_break',
  STOPWATCH = 'stopwatch'
}

// 计时器状态数据
export interface TimerState {
  phase: TimerPhase;
  remainingSeconds: number;
  currentRound: number;
  totalRounds: number;
  isRunning: boolean;
  switchCount: number;
}

// 评分规则
export interface GradingRules {
  NORMAL_MAX_SWITCH: number;
  BIG_STREAK: number;
  BIG_MAX_SWITCH: number;
  GOLDEN_STREAK: number;
  ROTTEN_MIN_SWITCH: number;
}

export const DEFAULT_SETTINGS: UserSettings = {
  mode: 'classic',
  workMinutes: 25,
  breakMinutes: 5,
  longBreakMinutes: 15,
  roundsBeforeLongBreak: 4
};

export const GRADING: GradingRules = {
  NORMAL_MAX_SWITCH: 2,
  BIG_STREAK: 3,
  BIG_MAX_SWITCH: 1,
  GOLDEN_STREAK: 5,
  ROTTEN_MIN_SWITCH: 5
};

export function cloneSettings(s: UserSettings): UserSettings {
  return {
    mode: s.mode,
    workMinutes: s.workMinutes,
    breakMinutes: s.breakMinutes,
    longBreakMinutes: s.longBreakMinutes,
    roundsBeforeLongBreak: s.roundsBeforeLongBreak
  };
}
