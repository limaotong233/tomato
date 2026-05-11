import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;
const TAG = 'FocusMonitor';

/**
 * 应用切换监听器类
 * 用于监控应用前后台切换行为，统计切换次数并提供回调机制
 */
export class FocusMonitor {
  private switchCount: number = 0;
  private isMonitoring: boolean = false;
  private isPaused: boolean = false; // 休息期间暂停监听
  private onSwitchCallback: ((count: number) => void) | null = null;

  /**
   * 启动应用切换监控
   * @param onSwitch - 切换事件回调函数，参数为当前累计切换次数
   */
  startMonitoring(onSwitch: (count: number) => void): void {
    this.switchCount = 0;
    this.isMonitoring = true;
    this.isPaused = false;
    this.onSwitchCallback = onSwitch;
    hilog.info(DOMAIN, TAG, 'startMonitoring');
  }

  /**
   * 停止应用切换监控
   * @returns 返回监控期间累计的切换次数
   */
  stopMonitoring(): number {
    this.isMonitoring = false;
    this.isPaused = false;
    const count = this.switchCount;
    hilog.info(DOMAIN, TAG, 'stopMonitoring, switchCount: %{public}d', count);
    return count;
  }

  /**
   * 暂停监控（进入休息期时调用，此期间切换不计入统计）
   */
  pause(): void {
    this.isPaused = true;
    hilog.info(DOMAIN, TAG, 'monitoring paused (rest period)');
  }

  /**
   * 恢复监控（休息结束时调用）
   */
  resume(): void {
    this.isPaused = false;
    hilog.info(DOMAIN, TAG, 'monitoring resumed');
  }

  /**
   * 重置切换计数器
   */
  resetCount(): void {
    this.switchCount = 0;
  }

  /**
   * 获取当前累计的切换次数
   * @returns 当前切换次数
   */
  getSwitchCount(): number {
    return this.switchCount;
  }

  /**
   * 处理应用进入后台事件
   * 仅在监控中且未暂停状态下才会增加切换计数并触发回调
   */
  onAppBackground(): void {
    if (!this.isMonitoring || this.isPaused) return;
    this.switchCount++;
    hilog.info(DOMAIN, TAG, 'app background, switchCount: %{public}d', this.switchCount);
    if (this.onSwitchCallback) {
      this.onSwitchCallback(this.switchCount);
    }
  }

  /**
   * 处理应用进入前台事件
   * 仅在监控中且未暂停状态下记录日志
   */
  onAppForeground(): void {
    if (!this.isMonitoring || this.isPaused) return;
    hilog.info(DOMAIN, TAG, 'app foreground');
  }
}
