import { router } from '@kit.ArkUI';
import { TimerService } from '../services/TimerService';
import { FocusMonitor } from '../services/FocusMonitor';
import { gradeTomato } from '../services/TomatoGrader';
import { insertTomato, getTodayTomatoes, getAllTomatoes, initDb } from '../services/TomatoStore';
import { loadSettings, saveSettings } from '../services/PreferencesService';
import { SettingsPanel } from '../components/SettingsPanel';
import {
  TimerState, TimerPhase, UserSettings, TomatoRecord, TomatoType, DEFAULT_SETTINGS, cloneSettings
} from '../model/TomatoTypes';

@ComponentV2
struct RoundSelector {
  @Param currentRound: number = 1;
  @Param totalRounds: number = 4;
  @Param isRunning: boolean = false;
  @Event onRoundsChange: (val: number) => void = () => {};

  build() {
    Row() {
      Text('轮数')
        .fontSize(14)
        .fontColor('#8B7355')
      Blank()
      Text('-')
        .fontSize(20)
        .fontColor(this.isRunning ? '#D4C4A8' : '#8B7355')
        .width(32)
        .height(32)
        .textAlign(TextAlign.Center)
        .backgroundColor(this.isRunning ? 'rgba(139,119,101,0.05)' : '#F5F0E8')
        .borderRadius(16)
        .onClick(() => {
          if (!this.isRunning && this.totalRounds > 1) {
            this.onRoundsChange(this.totalRounds - 1);
          }
        })
      Text(`${this.currentRound}/${this.totalRounds}`)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#5D4037')
        .margin({ left: 12, right: 12 })
      Text('+')
        .fontSize(20)
        .fontColor(this.isRunning ? '#D4C4A8' : '#8B7355')
        .width(32)
        .height(32)
        .textAlign(TextAlign.Center)
        .backgroundColor(this.isRunning ? 'rgba(139,119,101,0.05)' : '#F5F0E8')
        .borderRadius(16)
        .onClick(() => {
          if (!this.isRunning && this.totalRounds < 10) {
            this.onRoundsChange(this.totalRounds + 1);
          }
        })
    }
    .width('90%')
    .padding({ left: 20, right: 20, top: 12, bottom: 12 })
    .borderRadius(16)
    .backgroundColor('rgba(255,255,255,0.7)')
    .border({
      width: 1,
      color: 'rgba(139,119,101,0.15)',
      style: BorderStyle.Dashed
    })
  }
}

@Entry
@Component
struct Index {
  @State timerState: TimerState = {
    phase: TimerPhase.IDLE,
    remainingSeconds: DEFAULT_SETTINGS.workMinutes * 60,
    currentRound: 1,
    totalRounds: DEFAULT_SETTINGS.roundsBeforeLongBreak,
    isRunning: false,
    switchCount: 0
  };
  @State todayTomatoes: TomatoRecord[] = [];
  @State totalTomatoCount: number = 0;
  @State showSettings: boolean = false;
  @State settings: UserSettings = cloneSettings(DEFAULT_SETTINGS);

  private timerService: TimerService = new TimerService();
  private context: Context = getContext();

  aboutToAppear(): void {
    initDb(this.context).then(() => {
      this.loadData();
    });

    let previousPhase = TimerPhase.IDLE;
    this.timerService.setStateChangeCallback((state) => {
      if (state.phase !== previousPhase) {
        previousPhase = state.phase;
      }
      this.timerState = state;
    });

    this.timerService.setPhaseCompleteCallback((phase) => {
      if (phase === TimerPhase.WORK) {
        this.handleWorkComplete(false);
      }
    });
  }

  aboutToDisappear(): void {
    this.timerService.destroy();
  }

  private async loadData(): Promise<void> {
    this.settings = await loadSettings(this.context);
    this.timerService.setSettings(this.settings);
    this.todayTomatoes = await getTodayTomatoes(this.context);
    const all = await getAllTomatoes(this.context);
    this.totalTomatoCount = all.length;
  }

  private handleWorkComplete(abandoned: boolean): void {
    const isStopwatch = this.settings.mode === 'stopwatch';
    const totalWorkSeconds = this.settings.workMinutes * 60;
    const elapsedSeconds = isStopwatch
      ? this.timerState.remainingSeconds
      : totalWorkSeconds - this.timerState.remainingSeconds;
    const durationMinutes = elapsedSeconds / 60;

    const type = gradeTomato({
      abandoned,
      isStopwatch,
      durationMinutes,
      elapsedSeconds
    });

    if (type === null) {
      return;
    }

    const record: TomatoRecord = {
      id: Date.now().toString(),
      type,
      completedAt: Date.now(),
      duration: durationMinutes,
      switchCount: 0,
      streak: 0,
      abandoned
    };

    insertTomato(this.context, record).then(() => {
      const newList: TomatoRecord[] = [record];
      for (const t of this.todayTomatoes) {
        newList.push(t);
      }
      this.todayTomatoes = newList;
      this.totalTomatoCount++;
    });
  }

  private formatTime(seconds: number): string {
    const m = Math.floor(seconds / 60);
    const s = seconds % 60;
    return `${m.toString().padStart(2, '0')}:${s.toString().padStart(2, '0')}`;
  }

  private getPhaseText(): string {
    switch (this.timerState.phase) {
      case TimerPhase.IDLE: return '准备开始';
      case TimerPhase.WORK: return '专注中';
      case TimerPhase.SHORT_BREAK: return '短休息';
      case TimerPhase.LONG_BREAK: return '长休息';
      case TimerPhase.STOPWATCH: return '专注中';
    }
  }

  private getButtonText(): string {
    if (this.timerState.isRunning) return '暂停';
    if (this.timerState.phase === TimerPhase.IDLE) return '开始专注';
    return '继续';
  }

  private getStopButtonText(): string {
    if (this.isBreakPhase()) return '结束';
    return this.settings.mode === 'stopwatch' ? '结束专注' : '放弃';
  }

  private isBreakPhase(): boolean {
    return this.timerState.phase === TimerPhase.SHORT_BREAK || this.timerState.phase === TimerPhase.LONG_BREAK;
  }

  private getModeLabel(): string {
    if (this.settings.mode === 'classic') return '经典模式';
    if (this.settings.mode === 'stopwatch') return '正计时';
    return '自定义';
  }

  build() {
    Stack() {
      Column() {
        // 顶部标题栏
        Row() {
          Text('番茄')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#5D4037')
          Image($r('app.media.icon_setting'))
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain)
            .margin({ left: 8 })
            .onClick(() => {
              this.showSettings = !this.showSettings;
            })
          Blank()
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 8 })

        // 计时器卡片
        Column() {
          Text(this.getPhaseText())
            .fontSize(14)
            .fontColor('#8B7355')
            .letterSpacing(2)

          Text(this.formatTime(this.timerState.remainingSeconds))
            .fontSize(72)
            .fontWeight(FontWeight.Bold)
            .fontColor('#5D4037')
            .fontFamily('Fredoka One')
            .margin({ top: 8 })

          Row({ space: 12 }) {
            Button(this.getButtonText())
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .linearGradient({
                direction: GradientDirection.Bottom,
                colors: [['#D4A574', 0.0], ['#B8865A', 1.0]]
              })
              .borderRadius(25)
              .width(this.settings.mode === 'stopwatch' && this.timerState.phase === TimerPhase.STOPWATCH ? 130 : 160)
              .height(48)
              .onClick(() => {
                if (this.timerState.isRunning) {
                  this.timerService.pause();
                } else {
                  this.timerService.start();
                }
              })

            if (this.settings.mode === 'stopwatch' && this.timerState.phase === TimerPhase.STOPWATCH) {
              Button(this.getStopButtonText())
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#5D4037')
                .backgroundColor(Color.White)
                .borderRadius(25)
                .width(130)
                .height(48)
                .border({ width: 2, color: '#B8865A' })
                .onClick(() => {
                  this.handleWorkComplete(false);
                  this.timerService.stop();
                })
            }

            if (this.settings.mode !== 'stopwatch' && this.timerState.isRunning) {
              Button(this.getStopButtonText())
                .fontSize(14)
                .fontColor('#999')
                .backgroundColor('#F5F5F5')
                .borderRadius(25)
                .width(80)
                .height(40)
                .onClick(() => {
                  if (this.isBreakPhase()) {
                    this.timerService.skipBreak();
                  } else {
                    this.handleWorkComplete(true);
                    this.timerService.stop();
                  }
                })
            }
          }
          .margin({ top: 20 })

          Row() {
            Text(`第 ${this.timerState.currentRound}/${this.timerState.totalRounds} 轮`)
              .fontSize(12)
              .fontColor('#8B7355')
              .backgroundColor('rgba(139,119,101,0.1)')
              .borderRadius(12)
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            Text(this.getModeLabel())
              .fontSize(12)
              .fontColor('#8B7355')
              .backgroundColor('rgba(139,119,101,0.1)')
              .borderRadius(12)
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .margin({ left: 8 })
          }
          .margin({ top: 15 })
        }
        .width('90%')
        .padding(30)
        .borderRadius(24)
        .backgroundColor('rgba(255,255,255,0.85)')
        .border({
          width: 2,
          color: 'rgba(139,119,101,0.2)',
          style: BorderStyle.Dashed
        })
        .margin({ top: 16 })

        // 轮数设置（仅自定义模式显示）
        if (this.settings.mode === 'custom') {
          RoundSelector({
            currentRound: this.timerState.currentRound,
            totalRounds: this.timerState.totalRounds,
            isRunning: this.timerState.isRunning,
            onRoundsChange: (val: number) => {
              this.settings.roundsBeforeLongBreak = val;
              this.timerState.totalRounds = val;
              saveSettings(this.context, this.settings);
            }
          })
          .margin({ top: 12 })
        }

        // 今日收获卡片
        Column() {
          Text('今日收获')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#5D4037')
            .margin({ bottom: 14 })

          Row() {
            ForEach(this.todayTomatoes.slice(0, 4), (_: TomatoRecord, idx: number) => {
              Column() {
                if (idx < this.todayTomatoes.length) {
                  Image(this.getTomatoImage(this.todayTomatoes[idx].type))
                    .width(40)
                    .height(40)
                    .objectFit(ImageFit.Contain)
                } else {
                  Column()
                    .width(32)
                    .height(32)
                    .borderRadius(16)
                    .border({
                      width: 2,
                      color: 'rgba(139,119,101,0.2)',
                      style: BorderStyle.Dashed
                    })
                }
              }
              .width(55)
              .height(55)
              .borderRadius(27.5)
              .backgroundColor(idx < this.todayTomatoes.length ? this.getTomatoBgColor(this.todayTomatoes[idx].type) : 'rgba(255,255,255,0.5)')
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
              .margin({ left: 8, right: 8 })
              .border({
                width: idx < this.todayTomatoes.length ? 0 : 1,
                color: 'rgba(139,119,101,0.15)',
                style: BorderStyle.Dashed
              })
              .shadow(idx < this.todayTomatoes.length ? {
                radius: 10,
                color: 'rgba(180,130,130,0.3)',
                offsetX: 4,
                offsetY: 4
              } : undefined)
            })
          }
          .justifyContent(FlexAlign.Center)
        }
        .width('90%')
        .padding(20)
        .borderRadius(20)
        .backgroundColor('rgba(255,255,255,0.75)')
        .border({
          width: 2,
          color: 'rgba(139,119,101,0.15)',
          style: BorderStyle.Dashed
        })
        .margin({ top: 16 })

        // 农场入口卡片
        Row() {
          Image($r('app.media.icon_tomato_farm'))
            .width(28)
            .height(28)
            .objectFit(ImageFit.Contain)
          Column() {
            Text('我的农场')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#5D4037')
            Text(`已种植 ${this.totalTomatoCount} 颗番茄`)
              .fontSize(13)
              .fontColor('#8B7355')
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })

          Blank()

          Text('→')
            .fontSize(20)
            .fontColor('#5D4037')
            .width(36)
            .height(36)
            .borderRadius(18)
            .backgroundColor('rgba(139,119,101,0.15)')
            .textAlign(TextAlign.Center)
        }
        .width('90%')
        .padding(22)
        .borderRadius(20)
        .backgroundColor('rgba(255,255,255,0.7)')
        .border({
          width: 2,
          color: 'rgba(139,119,101,0.2)',
          style: BorderStyle.Dashed
        })
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .margin({ top: 16 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/FarmPage' });
        })

        Blank()
      }
      .width('100%')
      .height('100%')
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [['#F5F0E8', 0.0], ['#E8DCC8', 0.5], ['#D4C4A8', 1.0]]
      })

      // 设置面板覆盖层
      SettingsPanel({
        settings: $settings,
        showPanel: $showSettings,
        onSave: (newSettings: UserSettings) => {
          const saved = cloneSettings(newSettings);
          const oldMode = this.settings.mode;
          const oldWork = this.settings.workMinutes;
          const oldRounds = this.settings.roundsBeforeLongBreak;
          this.settings = saved;
          this.timerService.setSettings(saved);
          // 仅在关键设置变化且计时器未运行时更新显示
          if (!this.timerState.isRunning && this.timerState.phase === TimerPhase.IDLE) {
            if (saved.mode !== oldMode || saved.workMinutes !== oldWork || saved.roundsBeforeLongBreak !== oldRounds) {
              if (saved.mode === 'stopwatch') {
                this.timerState.remainingSeconds = 0;
              } else {
                this.timerState.remainingSeconds = saved.workMinutes * 60;
              }
              this.timerState.totalRounds = saved.roundsBeforeLongBreak;
            }
          }
          saveSettings(this.context, saved);
        }
      })
    }
    .width('100%')
    .height('100%')
  }

  private getTomatoImage(type: string): Resource {
    switch (type) {
      case 'big': return $r('app.media.tomato_big');
      case 'golden': return $r('app.media.tomato_golden');
      case 'rotten': return $r('app.media.tomato_rotten');
      default: return $r('app.media.tomato_normal');
    }
  }

  private getTomatoBgColor(type: string): string {
    switch (type) {
      case 'normal': return '#FFCDD2';
      case 'big': return '#FFE0B2';
      case 'golden': return '#FFF9C4';
      case 'rotten': return '#D7CCC8';
      default: return '#FFCDD2';
    }
  }
}
