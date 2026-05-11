import { TimerState, TimerPhase, UserSettings, DEFAULT_SETTINGS, cloneSettings } from '../model/TomatoTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;
const TAG = 'TimerService';

export type TimerCallback = (state: TimerState) => void;

export class TimerService {
  private state: TimerState;
  private settings: UserSettings;
  private timerId: number = -1;
  private onStateChange: TimerCallback | null = null;
  private onPhaseComplete: ((phase: TimerPhase) => void) | null = null;
  // 目标结束时间戳（倒计时）或开始时间戳（正计时）
  private targetTimestamp: number = 0;

  constructor() {
    this.settings = cloneSettings(DEFAULT_SETTINGS);
    this.state = this.createInitialState();
  }

  private createInitialState(): TimerState {
    return {
      phase: TimerPhase.IDLE,
      remainingSeconds: this.settings.mode === 'stopwatch' ? 0 : this.settings.workMinutes * 60,
      currentRound: 1,
      totalRounds: this.settings.roundsBeforeLongBreak,
      isRunning: false,
      switchCount: 0
    };
  }

  private cloneState(): TimerState {
    return {
      phase: this.state.phase,
      remainingSeconds: this.state.remainingSeconds,
      currentRound: this.state.currentRound,
      totalRounds: this.state.totalRounds,
      isRunning: this.state.isRunning,
      switchCount: this.state.switchCount
    };
  }

  setSettings(settings: UserSettings): void {
    this.settings = settings;
    if (this.state.phase === TimerPhase.IDLE) {
      this.state = this.createInitialState();
      this.notifyStateChange();
    }
  }

  resetToIdle(): void {
    this.stopTimer();
    this.state = this.createInitialState();
    this.notifyStateChange();
  }

  setStateChangeCallback(callback: TimerCallback): void {
    this.onStateChange = callback;
  }

  setPhaseCompleteCallback(callback: (phase: TimerPhase) => void): void {
    this.onPhaseComplete = callback;
  }

  getState(): TimerState {
    return this.cloneState();
  }

  start(): void {
    if (this.state.isRunning) return;

    if (this.state.phase === TimerPhase.IDLE) {
      if (this.settings.mode === 'stopwatch') {
        this.state.phase = TimerPhase.STOPWATCH;
        this.state.remainingSeconds = 0;
        this.targetTimestamp = Date.now(); // 记录开始时间
      } else {
        this.state.phase = TimerPhase.WORK;
        this.state.remainingSeconds = this.settings.workMinutes * 60;
        this.targetTimestamp = Date.now() + this.settings.workMinutes * 60 * 1000;
      }
    } else {
      // 恢复计时：根据当前 remainingSeconds 重新计算目标时间
      if (this.state.phase === TimerPhase.STOPWATCH) {
        this.targetTimestamp = Date.now() - this.state.remainingSeconds * 1000;
      } else {
        this.targetTimestamp = Date.now() + this.state.remainingSeconds * 1000;
      }
    }

    this.state.isRunning = true;
    this.timerId = setInterval(() => this.tick(), 1000);
    this.notifyStateChange();
    hilog.info(DOMAIN, TAG, 'timer started, phase: %{public}s', this.state.phase);
  }

  pause(): void {
    if (!this.state.isRunning) return;
    // 暂停时先同步一次时间
    this.syncTime();
    this.stopTimer();
    this.state.isRunning = false;
    this.notifyStateChange();
  }

  stop(): void {
    this.stopTimer();
    this.state = this.createInitialState();
    this.notifyStateChange();
  }

  abandon(): void {
    this.stopTimer();
    if (this.onPhaseComplete) {
      this.onPhaseComplete(this.state.phase);
    }
  }

  skipBreak(): void {
    this.stopTimer();
    // 跳过休息，直接进入下一工作阶段
    if (this.state.phase === TimerPhase.SHORT_BREAK) {
      this.state.currentRound++;
    }
    this.state.phase = TimerPhase.WORK;
    this.state.remainingSeconds = this.settings.workMinutes * 60;
    this.state.switchCount = 0;
    this.start();
  }

  // 基于时间戳同步剩余时间
  private syncTime(): boolean {
    const now = Date.now();
    if (this.state.phase === TimerPhase.STOPWATCH) {
      this.state.remainingSeconds = Math.floor((now - this.targetTimestamp) / 1000);
      return false;
    } else {
      const diff = this.targetTimestamp - now;
      // 触发结束
      if (diff <= 0) {
        this.state.remainingSeconds = 0;
        return true;
      }
      this.state.remainingSeconds = Math.ceil(diff / 1000) - 1;
      return false;
    }
  }

  private tick(): void {
    const timeUp = this.syncTime();

    if (timeUp) {
      this.onPhaseEnd();
      return;
    }

    this.notifyStateChange();
  }

  private onPhaseEnd(): void {
    this.stopTimer();

    const completedPhase = this.state.phase;

    if (completedPhase === TimerPhase.WORK) {
      if (this.onPhaseComplete) {
        this.onPhaseComplete(completedPhase);
      }

      if (this.state.currentRound >= this.settings.roundsBeforeLongBreak) {
        this.state.phase = TimerPhase.LONG_BREAK;
        this.state.remainingSeconds = this.settings.longBreakMinutes * 60;
        this.state.currentRound = 1;
      } else {
        this.state.phase = TimerPhase.SHORT_BREAK;
        this.state.remainingSeconds = this.settings.breakMinutes * 60;
      }
    } else {
      if (completedPhase === TimerPhase.SHORT_BREAK) {
        this.state.currentRound++;
      }
      this.state.phase = TimerPhase.WORK;
      this.state.remainingSeconds = this.settings.workMinutes * 60;
      this.state.switchCount = 0;
    }

    // 自动开始下一阶段
    this.start();
  }

  private stopTimer(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
    this.state.isRunning = false;
  }

  private notifyStateChange(): void {
    if (this.onStateChange) {
      this.onStateChange(this.cloneState());
    }
  }

  destroy(): void {
    this.stopTimer();
  }
}
