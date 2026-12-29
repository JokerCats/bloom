# Bloom Flutter 基础页面 Implementation Plan

**Goal:** 以冻结的 E 版设计实现 Flutter 应用骨架，能完整预览主要交互。
**Architecture:** Feature-first；app 管理导航和 Theme，features 管理业务视图和示例数据；局部状态用 setState。相比 Layer-first，按业务定位文件；不为未实现的业务预建抽象层。
**Tech Stack:** 现有 Flutter SDK、material_ui、flutter_test，不引入新依赖。
**Spec:** docs/design/bloom-home-baseline.md

## 约束
- 手机底部浮动导航，宽屏（>=720 logical pixels）侧栏。保留 E 版配色、清晰章节状态及继续学习入口。
- 首次启动展示问卷。水平、目标、时间必选，自由描述可选；支持直接体验示例课程。仅当前应用会话有效，提交不请求 AI，不声称已生成个性化课程。
- 示例单元沿用 E 的 4 章、1/4、25%。已完成及当前节点可打开明确标记的示例详情；锁定节点不可打开。复习和设置为明确标记的占位，设置只显示阿里云百炼并提供重填问卷入口。
- 不实现真实课程、存储、账号、TTS、AI API。无依赖及平台配置修改。

## 任务：实现可运行的页面骨架
- [x] RED: 更新 test/widget_test.dart，覆盖首屏问卷、校验/示例预览、375/768/1280 导航、章节详情、锁定节点、320 宽及返回。
- [x] GREEN: lib/main.dart 调用 BloomApp；app/bloom_app.dart 管理导航与问卷状态；app/bloom_theme.dart 定义 E tokens；app/bloom_navigation.dart 提供玻璃导航与背景。
- [x] GREEN: features/learning/learning_page.dart 与 chapter.dart 实现模拟章节；features/onboarding/onboarding_page.dart 实现问卷；review/review_page.dart、settings/settings_page.dart 提供占位内容。
- [x] 自动验证：dart format、flutter analyze --no-pub（无问题）、flutter test --no-pub（13 个通过）、macOS debug 构建成功。
- [ ] 用户运行 App，调整窗口宽度，完成实际视觉验收。
- [ ] 用户验收后亲自提交并 push；此轮不自动提交。

## 视觉验收后的调整（2026-12-29）
- 手机导航降低上下内边距及图标/文字间距，保留用户确认的 Item 外层上下各 3 logical pixels，导航总高度（含外边距）≤ 72 logical pixels，保持至少 44 logical pixels 的触摸高度；标题区每日时长恢复右上角（320、375 宽度测试）。
- 用户确认 macOS 窗口最小内容尺寸 360 × 600 pt，不固定宽高比。使用 AppKit NSWindow.contentMinSize，无新依赖；RunnerTests 先失败（原值 0 × 0）后通过，同时确认仍可调整大小。

- 手机学习按钮铺满卡片内容区，宽屏保持右侧按钮；单元名称与进度始终并排。320/375 两种尺寸的 4 个布局测试先失败后通过。
- Windows Runner 通过 WM_GETMINMAXINFO 和 AdjustWindowRectExForDpi 将 360×600 逻辑内容尺寸转换为对应的最小外框；两桌面平台都保留操作系统默认的最大化和窗口大小上限。Windows 真机编译与运行待验证：100%、125%、150% 缩放拖到最小，确认客户端区域；跨 DPI 屏幕拖动，检查缩放、最大化、恢复和窄屏导航。

## 平台范围调整（2026-12-29）
用户确认正式目标仅 Android、iOS（包含 iPad），暂停桌面端开发。撤回尚未提交的 Windows 窗口适配；已有 macOS 工程、原生窗口测试暂留作开发验证，不作为发布需求。先补齐 iOS 工程并验证移动端运行，再单独清理桌面工程。响应式布局继续服务手机与平板。
