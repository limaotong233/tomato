import { UserSettings, DEFAULT_SETTINGS, cloneSettings } from '../model/TomatoTypes';

@ComponentV2
struct SettingRowWidget {
  @Param label: string = '';
  @Param value: number = 0;
  @Param minValue: number = 1;
  @Param maxValue: number = 60;
  @Param field: string = '';
  @Event onMinus: (field: string) => void = () => {};
  @Event onPlus: (field: string) => void = () => {};
  @Event onTapValue: (field: string, label: string, value: number, min: number, max: number) => void = () => {};

  build() {
    Row() {
      Text(this.label)
        .fontSize(14)
        .fontColor('#8B7355')
      Blank()
      Text('-')
        .fontSize(20)
        .fontColor(this.value <= this.minValue ? '#D4C4A8' : '#8B7355')
        .width(30)
        .height(30)
        .textAlign(TextAlign.Center)
        .backgroundColor(this.value <= this.minValue ? 'rgba(139,119,101,0.05)' : '#F5F0E8')
        .borderRadius(15)
        .onClick(() => {
          if (this.value > this.minValue) {
            this.onMinus(this.field);
          }
        })
      Text(`${this.value}`)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#5D4037')
        .width(45)
        .textAlign(TextAlign.Center)
        .decoration({ type: TextDecorationType.Underline, color: '#D4C4A8' })
        .onClick(() => {
          this.onTapValue(this.field, this.label, this.value, this.minValue, this.maxValue);
        })
      Text('+')
        .fontSize(20)
        .fontColor(this.value >= this.maxValue ? '#D4C4A8' : '#8B7355')
        .width(30)
        .height(30)
        .textAlign(TextAlign.Center)
        .backgroundColor(this.value >= this.maxValue ? 'rgba(139,119,101,0.05)' : '#F5F0E8')
        .borderRadius(15)
        .onClick(() => {
          if (this.value < this.maxValue) {
            this.onPlus(this.field);
          }
        })
    }
    .width('100%')
    .padding({ left: 20, right: 20 })
    .margin({ bottom: 12 })
  }
}

@Component
export struct SettingsPanel {
  @Link settings: UserSettings;
  @Link showPanel: boolean;
  @State showPicker: boolean = false;
  @State pickerTarget: string = '';
  @State pickerLabel: string = '';
  @State pickerValue: number = 0;
  @State pickerMin: number = 1;
  @State pickerMax: number = 60;
  onSave: (settings: UserSettings) => void = () => {};

  private getPickerRange(): string[] {
    const arr: string[] = [];
    for (let i = this.pickerMin; i <= this.pickerMax; i++) {
      arr.push(`${i}`);
    }
    return arr;
  }

  build() {
    if (this.showPanel) {
      Stack() {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0,0,0,0.4)')
          .onClick(() => {
            this.showPanel = false;
          })

        Column() {
          Text('设置')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#5D4037')
            .margin({ bottom: 20 })

          // 模式切换
          Column() {
            Text('模式')
              .fontSize(14)
              .fontColor('#8B7355')
              .alignSelf(ItemAlign.Start)
              .margin({ left: 20, bottom: 8 })
            Row({ space: 8 }) {
              Text('经典')
                .fontSize(13)
                .fontColor(this.settings.mode === 'classic' ? Color.White : '#8B7355')
                .backgroundColor(this.settings.mode === 'classic' ? '#B8865A' : '#F5F0E8')
                .borderRadius(15)
                .padding({ left: 15, right: 15, top: 6, bottom: 6 })
                .onClick(() => {
                  this.settings = cloneSettings(DEFAULT_SETTINGS);
                })
              Text('自定义')
                .fontSize(13)
                .fontColor(this.settings.mode === 'custom' ? Color.White : '#8B7355')
                .backgroundColor(this.settings.mode === 'custom' ? '#B8865A' : '#F5F0E8')
                .borderRadius(15)
                .padding({ left: 15, right: 15, top: 6, bottom: 6 })
                .onClick(() => {
                  this.settings.mode = 'custom';
                  this.settings = cloneSettings(this.settings);
                })
              Text('正计时')
                .fontSize(13)
                .fontColor(this.settings.mode === 'stopwatch' ? Color.White : '#8B7355')
                .backgroundColor(this.settings.mode === 'stopwatch' ? '#B8865A' : '#F5F0E8')
                .borderRadius(15)
                .padding({ left: 15, right: 15, top: 6, bottom: 6 })
                .onClick(() => {
                  this.settings.mode = 'stopwatch';
                  this.settings = cloneSettings(this.settings);
                })
            }
          }
          .width('100%')
          .margin({ bottom: 10 })

          if (this.settings.mode === 'stopwatch') {
            Text('从 0 开始计时，想停就停，最少专注 5 分钟可获得番茄')
              .fontSize(12)
              .fontColor('#8B7355')
              .margin({ left: 20, right: 20, bottom: 10 })
          }

          if (this.settings.mode === 'classic') {
            Text('标准番茄钟：25 分钟专注 + 5 分钟休息，4 轮后长休息 15 分钟')
              .fontSize(12)
              .fontColor('#8B7355')
              .margin({ left: 20, right: 20, bottom: 10 })
          }

          if (this.settings.mode === 'custom') {
            Scroll() {
              Column() {
                SettingRowWidget({
                  label: '专注时长(分钟)',
                  value: this.settings.workMinutes,
                  minValue: 1,
                  maxValue: 60,
                  field: 'workMinutes',
                  onMinus: (f: string) => { this.settings.workMinutes--; this.settings = cloneSettings(this.settings); },
                  onPlus: (f: string) => { this.settings.workMinutes++; this.settings = cloneSettings(this.settings); },
                  onTapValue: (f: string, l: string, v: number, min: number, max: number) => {
                    this.pickerTarget = f;
                    this.pickerLabel = l;
                    this.pickerValue = v;
                    this.pickerMin = min;
                    this.pickerMax = max;
                    this.showPicker = true;
                  }
                })
                SettingRowWidget({
                  label: '短休息(分钟)',
                  value: this.settings.breakMinutes,
                  minValue: 1,
                  maxValue: 30,
                  field: 'breakMinutes',
                  onMinus: (f: string) => { this.settings.breakMinutes--; this.settings = cloneSettings(this.settings); },
                  onPlus: (f: string) => { this.settings.breakMinutes++; this.settings = cloneSettings(this.settings); },
                  onTapValue: (f: string, l: string, v: number, min: number, max: number) => {
                    this.pickerTarget = f;
                    this.pickerLabel = l;
                    this.pickerValue = v;
                    this.pickerMin = min;
                    this.pickerMax = max;
                    this.showPicker = true;
                  }
                })
                SettingRowWidget({
                  label: '长休息(分钟)',
                  value: this.settings.longBreakMinutes,
                  minValue: 1,
                  maxValue: 30,
                  field: 'longBreakMinutes',
                  onMinus: (f: string) => { this.settings.longBreakMinutes--; this.settings = cloneSettings(this.settings); },
                  onPlus: (f: string) => { this.settings.longBreakMinutes++; this.settings = cloneSettings(this.settings); },
                  onTapValue: (f: string, l: string, v: number, min: number, max: number) => {
                    this.pickerTarget = f;
                    this.pickerLabel = l;
                    this.pickerValue = v;
                    this.pickerMin = min;
                    this.pickerMax = max;
                    this.showPicker = true;
                  }
                })
                SettingRowWidget({
                  label: '长休息间隔(轮)',
                  value: this.settings.roundsBeforeLongBreak,
                  minValue: 2,
                  maxValue: 10,
                  field: 'rounds',
                  onMinus: (f: string) => { this.settings.roundsBeforeLongBreak--; this.settings = cloneSettings(this.settings); },
                  onPlus: (f: string) => { this.settings.roundsBeforeLongBreak++; this.settings = cloneSettings(this.settings); },
                  onTapValue: (f: string, l: string, v: number, min: number, max: number) => {
                    this.pickerTarget = f;
                    this.pickerLabel = l;
                    this.pickerValue = v;
                    this.pickerMin = min;
                    this.pickerMax = max;
                    this.showPicker = true;
                  }
                })
              }
            }
            .height(300)
            .scrollBar(BarState.Off)
          }

          Button('保存')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .backgroundColor('#B8865A')
            .borderRadius(20)
            .width('80%')
            .height(42)
            .margin({ top: 15 })
            .onClick(() => {
              this.onSave(this.settings);
              this.showPanel = false;
            })
        }
        .width('85%')
        .padding({ top: 25, bottom: 25 })
        .borderRadius(20)
        .backgroundColor(Color.White)
        .shadow({
          radius: 20,
          color: 'rgba(0,0,0,0.15)',
          offsetX: 0,
          offsetY: 4
        })

        // 滚动选择器弹窗
        if (this.showPicker) {
          Column() {
            Column() {
              Row() {
                Text('取消')
                  .fontSize(14)
                  .fontColor('#999')
                  .onClick(() => {
                    this.showPicker = false;
                  })
                Blank()
                Text(this.pickerLabel.replace('(分钟)', '').replace('(轮)', ''))
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#5D4037')
                Blank()
                Text('确定')
                  .fontSize(14)
                  .fontColor(Color.White)
                  .fontWeight(FontWeight.Bold)
                  .backgroundColor('#B8865A')
                  .borderRadius(12)
                  .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                  .onClick(() => {
                    this.applyPickerValue();
                    this.showPicker = false;
                  })
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 15, bottom: 10 })

              TextPicker({ range: this.getPickerRange(), selected: this.pickerValue - this.pickerMin })
                .height(180)
                .width('100%')
                .onChange((value: string | string[], index: number | number[]) => {
                  const idx = typeof index === 'number' ? index : 0;
                  this.pickerValue = idx + this.pickerMin;
                })
            }
            .width('80%')
            .borderRadius(16)
            .backgroundColor(Color.White)
            .shadow({
              radius: 20,
              color: 'rgba(0,0,0,0.2)',
              offsetX: 0,
              offsetY: 4
            })
          }
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0,0,0,0.4)')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.showPicker = false;
          })
        }
      }
      .width('100%')
      .height('100%')
    }
  }

  private applyPickerValue(): void {
    if (this.pickerTarget === 'workMinutes') {
      this.settings.workMinutes = this.pickerValue;
    } else if (this.pickerTarget === 'breakMinutes') {
      this.settings.breakMinutes = this.pickerValue;
    } else if (this.pickerTarget === 'longBreakMinutes') {
      this.settings.longBreakMinutes = this.pickerValue;
    } else if (this.pickerTarget === 'rounds') {
      this.settings.roundsBeforeLongBreak = this.pickerValue;
    }
    this.settings = cloneSettings(this.settings);
  }
}
