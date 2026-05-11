# 番茄

一款鸿蒙元服务番茄钟，用可爱的番茄种植来激励专注。

<p align="center">
  <img src="screenshots/home.png" width="250" />
  <img src="screenshots/timer.png" width="250" />
  <img src="screenshots/farm.png" width="250" />
</p>

## 功能

- **三种计时模式**：经典（25+5）、自定义、正计时
- **番茄种植系统**：完成专注获得随机品质的番茄（普通/大番茄/金番茄）
- **农场成就墙**：查看所有收获的番茄，统计专注数据
- **防误触**：1 分钟内放弃不计入烂番茄

## 技术栈

- HarmonyOS NEXT（API 12）
- ArkTS + ArkUI
- 元服务（installationFree）
- @ohos.data.preferences 数据存储

## 项目结构

```
entry/src/main/ets/
├── entryability/    # UIAbility 入口
├── pages/           # 页面（Index、FarmPage）
├── components/      # 可复用组件（SettingsPanel）
├── services/        # 业务逻辑（TimerService、TomatoStore、TomatoGrader）
└── model/           # 类型定义
```

## 构建

1. 使用 DevEco Studio 打开 `tomato` 目录
2. 等待 ohpm install 完成
3. 连接模拟器或真机，点击 Run

## 许可

MIT
