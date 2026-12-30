# English Journey 首页实现计划

> **For agentic workers:** Use superpowers:executing-plans. Implement and verify each step before proceeding.

**Goal:** 将旧 E 版学习首页替换为已确认的 English Journey 伦敦章节地图。
**Architecture:** Feature-first。现有 Chapter、Onboarding、BloomNavigation 和预览弹窗是复用边界；插画独立于课程节点和进度。先完成可操作的布局，再进行素材和视觉验收。
**Tech stack:** Flutter / Dart，保留当前 material_ui，不新增依赖。
**Spec:** [English Journey 视觉基准](../design/bloom-english-journey.md)

## 约束

- Android 优先；手机、iPad 可用。保留当前宽屏导航的适配逻辑，待真实 iPad 视觉验证后再调整。
- 不修改问卷、复习、设置的业务逻辑，不引入 AI、TTS、天气或新依赖。
- 保护现有 macOS 未提交的修改。仅用户确认后提交指定文件。
- 示例课程是演示数据，不绑定真实 AI 课程数量、城市或顺序。
- 节点、路径、文字、按钮与素材分离；不能将原型截图直接用作运行时地图。

## Task 1：统一主题与导航

**Files:** `lib/app/bloom_theme.dart`, `lib/app/bloom_navigation.dart`, `lib/features/learning/learning_page.dart`（仅配色）, `test/widget_test.dart`。
**Interface:** 保留 BloomColors、bloomTheme()、BloomBackground 和 BloomNavigation 的已有 API。

- [x] RED：新增主题验证，检查暖纸白背景（#F8F2E6）、森林绿主色（#244B36）及导航选中图标颜色；执行 flutter test test/widget_test.dart，确认颜色断言首先失败。
- [x] GREEN：更新 Design Tokens，移除旧蓝紫渐变与蓝色导航选中背景；导航保持 44dp 可点击高度、原有紧凑边距。按视觉基准选用暖白、炭灰、森林绿、砖红、褐灰。
- [x] 执行 flutter test --no-pub（16/16 通过）、flutter analyze --no-pub（No issues found）；三个新增测试均先因旧配色失败。
- [ ] 用户实际运行、review 变更。
- [ ] 用户认可后独立提交：`git commit -m "feat(theme): adopt English Journey palette"`（明确指定变更文件）。

## Task 2：可滚动的路线与固定操作区

**Files:** `lib/features/learning/chapter.dart`, `lib/features/learning/learning_page.dart`, `lib/app/bloom_app.dart`, `test/widget_test.dart`。
**Interface:** 保留 LearningPage(preferenceRecorded: bool)；允许可选 chapters 参数（默认 demoChapters），便于测试不同长度。保留已解锁章节预览行为。

- [ ] RED：调整旧 E 卡片专属测试。验证手机首屏通过底部入口与当前节点打开相同章节；向前滚动可到达最后章节；锁定节点不能进入；340×640/375×812/768×1024 下无溢出；短章节数据与长章节数据显示正确进度。
- [ ] GREEN：更新示例伦敦课程数据（12 章节仅用于演示）。移除顶部大卡片，保留简洁等级/进度；节点由状态、序号及名称生成；路径由 Flutter 绘制，底部继续学习固定在导航之上。按原型从底部开始向上探索，确保初始位置能看到当前章节；已完成及当前按钮保留可访问性，锁定章不可点击。预览仍明确标注示例。
- [ ] 检查底部导航及继续按钮不遮挡最后节点，长文本/高文字缩放无异常，返回学习页保留滚动位置。执行 flutter test 与 flutter analyze。
- [ ] 用户实际运行、review 后独立提交：`git commit -m "feat(learning): build scrollable journey map"`。

## Task 3：伦敦生活场景插画

**Files:** `assets/illustrations/` 中独立原创场景图，`pubspec.yaml`, 学习首页组件及 widget tests。
**Interface:** 场景仅为地图装饰，不承担文字、路径节点、按钮或课程状态。绘制独立 Flutter 路线和可点击节点。素材可按地图段替换和扩展。

- [x] 确认采用分段场景素材策略，避免整张大背景固定节点坐标。
- [ ] 准备原始手绘伦敦街景、公园、车站等素材；中间路线区域留白，避免插画盖住文字。
- [ ] RED：新增不同课程长度、滚动范围、装饰图与节点独立、锁定不可用的测试。
- [ ] GREEN：注册 Flutter assets 并在地图内容后渲染分段插画；图片数量与章节数解耦，缩放裁切不影响可操作性，无图时保持可用的纯色背景。
- [ ] 执行 flutter test、flutter analyze；运行 Android emulator 检查 5–6 个节点的首屏目标、滚动、景物与导航融合。必要时按实机截图调整。
- [ ] 用户认可后提交：`git commit -m "feat(learning): add illustrated London journey"`。

## Review focus

- 当前章变化或首章位置变化：初始视图能找到当前节点，继续入口正确。
- 动态课程长度：短/长列表进度和滚动正确，空列表安全显示空状态。
- 小屏与文字放大：信息不裁切，44dp 操作区，按钮/导航不覆盖节点。
- 锁定及已完成：状态图标、语义、交互均一致，非仅颜色区分。
- 切换标签/返回：滚动位置保留，装饰图加载失败不影响课程入口。
