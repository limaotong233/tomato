import { router } from '@kit.ArkUI';
import { getAllTomatoes } from '../services/TomatoStore';
import { TomatoRecord, TomatoType } from '../model/TomatoTypes';

@ComponentV2
struct StatItemWidget {
  @Param value: number = 0;
  @Param label: string = '';
  @Param icon: Resource = $r('app.media.tomato_normal');

  build() {
    Column() {
      Image(this.icon)
        .width(32)
        .height(32)
        .objectFit(ImageFit.Contain)
      Text(`${this.value}`)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#5D4037')
        .fontFamily('Fredoka One')
        .margin({ top: 4 })
      Text(this.label)
        .fontSize(11)
        .fontColor('#8B7355')
    }
  }
}

@Entry
@Component
struct FarmPage {
  @State tomatoes: TomatoRecord[] = [];
  @State normalCount: number = 0;
  @State bigCount: number = 0;
  @State goldenCount: number = 0;
  @State rottenCount: number = 0;
  private context: Context = getContext();

  aboutToAppear(): void {
    this.loadData();
  }

  private async loadData(): Promise<void> {
    this.tomatoes = await getAllTomatoes(this.context);
    for (const t of this.tomatoes) {
      if (t.type === TomatoType.NORMAL) this.normalCount++;
      else if (t.type === TomatoType.BIG) this.bigCount++;
      else if (t.type === TomatoType.GOLDEN) this.goldenCount++;
      else if (t.type === TomatoType.ROTTEN) this.rottenCount++;
    }
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Text('← 返回')
          .fontSize(16)
          .fontColor('#5D4037')
          .onClick(() => {
            router.back();
          })
        Blank()
        Text(`共 ${this.tomatoes.length} 颗`)
          .fontSize(14)
          .fontColor('#5D4037')
          .fontWeight(FontWeight.Bold)
          .margin({ right: 100 })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 16, bottom: 8 })

      // 成就统计卡片
      Row() {
        StatItemWidget({ value: this.normalCount, label: '番茄', icon: $r('app.media.tomato_normal') })
        StatItemWidget({ value: this.bigCount, label: '大番茄', icon: $r('app.media.tomato_big') })
        StatItemWidget({ value: this.goldenCount, label: '金番茄', icon: $r('app.media.tomato_golden') })
        StatItemWidget({ value: this.rottenCount, label: '烂番茄', icon: $r('app.media.tomato_rotten') })
      }
      .width('90%')
      .padding({ top: 16, bottom: 16 })
      .borderRadius(20)
      .backgroundColor('rgba(255,255,255,0.85)')
      .justifyContent(FlexAlign.SpaceAround)
      .margin({ top: 12 })

      // 种植网格 - 手绘风格（最近15个）
      Column() {
        Grid() {
          ForEach(this.tomatoes.slice(0, 15), (tomato: TomatoRecord, index: number) => {
            GridItem() {
              Column() {
                Image(this.getTomatoImage(tomato.type))
                  .width(this.getTomatoSize(tomato.type))
                  .height(this.getTomatoSize(tomato.type))
                  .objectFit(ImageFit.Contain)

              }
              .width('100%')
              .height('100%')
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
            }
            .width('100%')
            .aspectRatio(1)
            .borderRadius(16)
            .backgroundColor('rgba(255,255,255,0.6)')
            .border({
              width: 2,
              color: 'rgba(139,119,101,0.2)',
              style: BorderStyle.Dashed
            })
          })

          // 空位占格
          ForEach(Array(Math.max(0, 15 - Math.min(this.tomatoes.length, 15))), (_: undefined, index: number) => {
            GridItem() {
              Column() {
                Text('?')
                  .fontSize(28)
                  .fontColor('rgba(139,119,101,0.25)')
              }
              .width('100%')
              .height('100%')
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
            }
            .width('100%')
            .aspectRatio(1)
            .borderRadius(16)
            .backgroundColor('rgba(255,255,255,0.3)')
            .border({
              width: 2,
              color: 'rgba(139,119,101,0.15)',
              style: BorderStyle.Dashed
            })
          })
        }
        .columnsTemplate('1fr 1fr 1fr')
        .columnsGap(14)
        .rowsGap(14)
        .width('90%')
      }
      .height('73%')
      .width('90%')
      .padding({ top: 16, bottom: 20 })
      .borderRadius(20)
      .backgroundColor('rgba(255,255,255,0.5)')
      .margin({ top: 16 })

      Blank()
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [['#F5F0E8', 0.0], ['#E8DCC8', 0.5], ['#D4C4A8', 1.0]]
    })
  }

  private getTomatoImage(type: string): Resource {
    switch (type) {
      case 'big': return $r('app.media.tomato_big');
      case 'golden': return $r('app.media.tomato_golden');
      case 'rotten': return $r('app.media.tomato_rotten');
      default: return $r('app.media.tomato_normal');
    }
  }

  private getTypeName(type: string): string {
    switch (type) {
      case 'big': return '大番茄';
      case 'golden': return '金番茄';
      case 'rotten': return '烂番茄';
      default: return '普通番茄';
    }
  }

  private getTomatoSize(type: string): number {
    switch (type) {
      case 'big': return 60;
      case 'golden': return 65;
      case 'rotten': return 50;
      default: return 55;
    }
  }
}
