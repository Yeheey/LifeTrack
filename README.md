# LifeTrack

纯本地的鸿蒙习惯与饮水记录。没有后端，数据放在 Preferences 里。用来练习 ArkTS 声明式 UI、`@State` / `@Prop` / `@Link`，以及日期和连续打卡。

当前工程按 **HarmonyOS 26.0.1 / API 26** 配置，对应本机的 **DevEco Studio 26.0.1**。

| 项 | 值 |
| --- | --- |
| 包名 | `com.lifetrack.app` |
| 版本 | `1.0.0` |
| 最低 / 目标 SDK | `26.0.1` |
| 入口页面 | `entry/src/main/ets/pages/Index.ets` |
| 支持设备 | 手机、平板、2in1 |

## 最快启动

按这个顺序，先看到界面，再上模拟器。

### 1. 用 DevEco Studio 打开工程

1. 启动 **DevEco Studio 26**。
2. **Open**，选这个目录：`F:\Code\LifeTrack`。不要只打开上一级的 `F:\Code`。
3. 等右下角 Gradle / hvigor 同步结束。第一次会装依赖，多等一会儿。
4. 如果提示 SDK 不一致，打开 **Tools > SDK Manager**，确认已安装 **HarmonyOS 26.0.1**。工程写死的版本在根目录 `build-profile.json5`：

```json5
"compatibleSdkVersion": "26.0.1",
"targetSdkVersion": "26.0.1",
"runtimeOS": "HarmonyOS"
```

`modelVersion` 同样是 `26.0.1`，写在 `oh-package.json5` 和 `hvigor/hvigor-config.json5`。API 26 不能再用旧的 `5.0.0(12)` 这种写法，也不能把 `modelVersion` 留在 `5.0.0`。

### 2. 先用预览器看界面

预览器不用签名，改 UI 也最快。

1. 打开 `entry/src/main/ets/pages/Index.ets`。
2. 右侧 **Previewer**，或菜单 **View > Tool Windows > Previewer**。
3. 点页面上的 `+250`、习惯卡片、底部「今日 / 习惯 / 统计」。

预览器**不会**走 Ability，所以没有 Preferences。`Index.loadData()` 发现没有上下文后，会塞一份示例数据，并且**不会写入磁盘**：

- 昨天：喝水达标、低糖饮食和早睡都完成了。
- 今天：已喝 750 ml，低糖饮食已打卡。
- 因此进度环不是空的，连续天数也能直接看到。

在预览器里点出来的记录，关掉预览就没了。要验证「杀进程再进来数据还在」，必须用模拟器或真机。

### 3. 签名后跑到模拟器或真机

未签名的包装不进设备。命令行编译时会出现：

`WARN: No signingConfig found for product default`

这是预期现象，签名在 IDE 里配：

1. **File > Project Structure > Signing Configs**。
2. 勾选 **Automatically generate signature**（自动签名）。
3. 按提示登录华为账号。没有账号就先注册一个。
4. 支持 **Support HarmonyOS**。自动签名会把证书写回 `build-profile.json5`，不要手改那一段。
5. 顶部运行配置选 **entry**。
6. 设备选模拟器或已打开 USB 调试的真机，点运行。

模拟器：菜单 **Tools > Device Manager**，新建一个 API 26 的手机镜像，等它启动完成再运行。真机需要打开开发者模式和 USB 调试，并用数据线连上。

第一次在设备上打开会写入 4 个默认习惯：

| 名称 | 类型 | 目标 |
| --- | --- | --- |
| 喝水 | `WATER` | 2000 ml |
| 低糖低脂饮食 | `DIET` | 每天 1 次 |
| 早睡 | `SLEEP` | 每天 1 次 |
| 自制饮品 | `CUSTOM` | 每天 1 次 |

喝水目标可以在「习惯」页用步进器改，范围 500–5000 ml，步进 100。进度环和「喝水」习惯共用这一个数。

### 4. 确认持久化生效

1. 在真机或模拟器里点 `+250`，再给「低糖低脂饮食」打卡。
2. 从最近任务划掉 LifeTrack，或直接停进程。
3. 重新打开。今天的饮水量和打卡应该还在。
4. 把系统日期改到明天再打开（测完改回来）。今天的环和打卡会归零，昨天的记录留在统计里。连续天数按「昨天完成了没有」重算，不会因为你重新打开就加一天。

## 三个页面怎么用

底部页签可以点，也可以左右滑。

**今日**

- 中间是饮水环，环内是「已喝 / 目标」。
- `+150`、`+250`、`+500` 加水，`−250` 减水，最低到 0，最高 9999 ml。
- 普通习惯点卡片或「打卡」切换完成；目标次数大于 1 时用 `− / +`。
- 「喝水」不在卡片上打卡，只看进度，用上面的按钮记。

**习惯**

- 顶部改每日饮水目标。步进器把新数值交给 `onGoalChange`，只有 `Index` 会写入目标并保存。
- 点某一行进入编辑：名称最多 12 字，可选类型、图标、颜色、目标。
- 「饮水」类型全局只能有一个。
- 编辑里可以删除。习惯最多 20 个。

**统计**

- 「本周」从周一开始，「本月」是当月日历。
- 完成率只统计已经开始的日子，习惯创建之前的日期不算失败。
- 当天如果还没全部完成，格子是浅蓝色，不会一早就算成未完成。
- 连续天数看到昨天为止；今天完成后才把今天算进去。中间断一天，从下一次完成重新数。

## 代码从哪看

界面状态在 `Index.ets`。打卡、跨天和统计在 `HabitStore`，其余计算在 `model/`。

```text
entry/src/main/ets/
├── entryability/EntryAbility.ets    启动时把 UIAbilityContext 交给 GlobalContext
├── pages/Index.ets                  @State、弹窗校验、三个 Tab
├── components/
│   ├── ProgressRing.ets             @Prop，饮水环
│   ├── HabitCard.ets                @Prop，今日习惯卡片
│   ├── NumberStepper.ets            @Prop + onCommit，目标和次数步进
│   ├── HabitEditDialog.ets          @Link，添加 / 编辑弹窗草稿
│   ├── DashboardTab.ets             今日
│   ├── HabitsTab.ets                习惯
│   └── StatsBoard.ets               统计
├── model/
│   ├── HabitModel.ets               习惯、每日记录、连续天数、JSON 读写
│   ├── HabitStore.ets               打卡、跨天、统计、序列化
│   ├── WaterModel.ets               饮水上下限
│   └── StatsModel.ets               周 / 月完成率
└── utils/
    ├── DateUtil.ets                 YYYY-MM-DD、周一、跨天
    ├── StorageUtil.ets              Preferences，写入后防抖落盘
    ├── GlobalContext.ets            保存 Ability 上下文
    └── Theme.ets                    颜色

entry/src/test/HabitLogic.test.ets   连续天数、读档、跨天
```

建议阅读顺序：

1. `Index.ets` 的 `build()`，看三个 Tab 怎么接状态。
2. `HabitStore.ets` 的 `addWater()`、`toggleHabit()`、`recompute()`，看一次点击之后数据怎么变。
3. `HabitModel.ets` 的 `calcStreak()` 和 `indexRecords()`。
4. `StorageUtil.ets`，看 `putSync` 和防抖后的 `flushSync`。

### 状态装饰器分别在哪

| 装饰器 | 位置 | 作用 |
| --- | --- | --- |
| `@State` | `Index` | 习惯列表、今日饮水量、饮水目标、统计结果。变了就重绘 |
| `@Prop` | `ProgressRing`、`HabitCard`、`NumberStepper`、「习惯」页的饮水目标 | 父组件把数据传下来。步进器改数值时走 `onCommit`，不直接改父状态 |
| `@Link` | `HabitEditDialog` 的名称、目标、类型、图标、颜色 | 弹窗改的是草稿。点保存后，父组件再写入 `HabitStore` |

V1 有个坑，代码里按这个处理了：只改 `habits[i].isDoneToday` 往往不会刷新界面。`HabitStore.recompute()` 会克隆出新的习惯对象，`Index.publish()` 再把整个数组赋回 `this.habits`。

`build()` 里不要写存盘、读盘或日期推算。那些在 `aboutToAppear()`、`onPageShow()` 和点击回调里。

### 数据存在哪

`StorageUtil` 使用 `@kit.ArkData` 的 Preferences：

- 库名：`lifetrack`
- 键：`store`
- 值：一整份 JSON 字符串

每次打卡、改目标、增删习惯都会 `putSync`，Preferences 里马上是最新 JSON。`flushSync` 防抖约 500ms，连续点击合并成一次落盘。离开页面（`onPageHide`）或页面销毁（`aboutToDisappear`）会立刻 `flushStoreNow()`。进程如果刚好在这 500ms 内被杀掉，最多丢掉还没 flush 的最后一次修改。

JSON 里只存稳定字段：习惯 id、名称、类型、目标、图标、颜色、创建日期，以及每日记录（日期、饮水量、每个习惯的完成次数）。「今天完成了没有」和连续天数不存，打开时用记录重算。历史记录保留最近 180 天。创建日如果是空的或不是 `YYYY-MM-DD`，读档时改用应用的 `createdAt`。

同一天反复打开不会清空今天。`onPageShow()` 发现日期变了，才按新的一天重算。页面停在前台时，定时器会对准下一次零点后再检查；日期变了就刷新标题和进度环，这次刷新不写盘。

### 连续天数

不要在点击时 `streak++`。用户可能漏打，也可能同一天点很多次。

`calcStreak()` 的规则：

1. 今天已经达标：从今天往回数，连续达标几天就是几。
2. 今天还没达标：从昨天往回数，今天先不打断连续记录。
3. 昨天没达标：结果是 0。今天一旦达标，就从 1 重新开始。
4. 不会数到这个习惯创建日之前。

喝水是否达标，看当天 `totalWater` 是否达到当前饮水目标。其他习惯看完成次数是否达到 `targetCount`。

## 命令行编译

IDE 同步成功之后也可以在工程根目录编译。本机 SDK 在 `E:\Software\DevEco Studio\sdk`，`local.properties` 里已经写了 `hwsdk.dir` 和 `sdk.dir`。这台机器换路径、或换一台电脑时，改这个文件，或让 DevEco 重新生成。`local.properties` 在 `.gitignore` 里，不要提交。

PowerShell：

```powershell
$env:JAVA_HOME = 'E:\Software\DevEco Studio\jbr'
$env:DEVECO_SDK_HOME = 'E:\Software\DevEco Studio\sdk'
& 'E:\Software\DevEco Studio\tools\hvigor\bin\hvigorw.bat' --mode module -p product=default -p module=entry@default assembleHap --no-daemon
```

成功时最后一行是 `BUILD SUCCESSFUL`。未配置签名时，签名任务会跳过并打出上面的 warning，ArkTS 编译本身已经通过。

产物在：

`entry/build/default/outputs/default/`

没有自动签名时，这个 hap 不能直接装到手机。调试安装用 IDE 的运行按钮。

## 改完没生效时看这里

**预览器是空的，或和真机数据不一样。**  
预览器走示例数据，真机走 Preferences。这是两套数据。

**真机第一次打开是空习惯，不是示例里的 750 ml。**  
示例只给预览器。真机第一次会创建 4 个默认习惯，饮水量是 0。

**改了卡片里的字段，界面不动。**  
回到 `HabitStore.recompute()`，确认是替换了整个 `habits` 数组，再由 `Index.publish()` 赋回 `@State`。

**弹窗里改了字，点保存没反应。**  
名称不能为空，最长 12 个字。已经有一个饮水习惯时，不能再加第二个。失败时会 toast，弹窗保持打开。

**同步报 SDK 或 modelVersion 错误。**  
对照 `build-profile.json5`、`oh-package.json5`、`hvigor/hvigor-config.json5` 三处都是 `26.0.1`。SDK Manager 里要有 HarmonyOS 26.0.1。

**运行按钮是灰的，或安装失败。**  
先看签名有没有勾自动签名，再看设备是不是已经在线。模拟器要等开机完成。

**ArkTS 编译报 `any` / `unknown`。**  
不要把 `JSON.parse` 的结果存成 `ESObject` 再到处传。本工程在 `parseStore()` 里转成 `PersistRoot`，再逐项抄进新的 class 实例。

## 优化记录

### 记录按日期索引

`calcStreak()` 和周/月统计原来每一天都用 `findRecord()` 扫记录数组。习惯多、连续天数往回看时，一次点击会做很多次字符串比较。

`HabitStore.recompute()` 开头调用 `indexRecords()`，建成 `HashMap<日期, DailyRecord>`。连续天数和统计改走 `lookupRecord()`。同一次刷新只建一张表。

### 落盘防抖

`writeStore()` 保留立刻 `putSync`。`flushSync` 推迟约 500ms，期间再次写入会重新计时。`onPageHide()` 和 `aboutToDisappear()` 兜底 flush。正常切后台或退出不会丢数据。进程在防抖窗口内被杀掉时，最多丢失最后一次修改。

### 周 / 月按当前页签计算

`recompute()` 只计算正在看的范围。切到另一个页签时，`selectRange()` 发现那一份统计还没跟上这次数据，再补算。

### 去掉无效的 @Observed

`Habit`、`DailyRecord`、`HabitCount`、`DayMark`、`HabitStat` 标过 `@Observed`，但没有任何组件使用 `@ObjectLink`，装饰器不生效，已经删除。

界面仍是 V1：`@State`、`@Prop`，弹窗草稿用 `@Link`。派生字段继续靠替换数组刷新。编辑弹窗还绑在 V1 的 `@Link` 上，这次没有整页迁到 `@ObservedV2` / `@ComponentV2`。

### 页面和逻辑分开

打卡、改目标、增删、跨天、统计、序列化在 `HabitStore`。`Index` 负责界面状态、弹窗校验，以及把 store 的结果赋回 `@State`。

`entry/src/test/HabitLogic.test.ets` 覆盖这些纯逻辑：

- 今天和昨天都完成，连续天数是 2。
- 昨天没完成、今天完成，从 1 重新数。
- 今天还没完成、昨天完成，连续天数留着昨天的。
- `createdDate` 为空时连续天数返回 0，不会一路数到 400 天上限。
- 读档时空的创建日回退到 `createdAt`。
- 跨到新的一天后，今天饮水量是 0，昨天的连续天数还在。

在 DevEco 里对这个文件运行 Local Test。模块依赖 `@ohos/hypium`。

### 饮水目标单向写入

「习惯」页不再用 `$waterGoal`。步进器回调 `onGoalChange(value)`，`Index.onWaterGoalChange()` 调用 `HabitStore.setWaterGoal()`。编辑喝水习惯并保存时，也走这一个方法，再 `recompute()`。喝水习惯的目标次数由重算时写回，和进度环用同一个数。

### 创建日校验

空字符串比任何 `YYYY-MM-DD` 都小，`cursor < habit.createdDate` 会一直为假，连续天数会顶到 400。`parseStore()` 发现创建日不合法时，改用应用的 `createdAt`；`createdAt` 也不合法时用当天。`calcStreak()` 如果仍然拿到非法日期，直接返回 0。

### 前台跨零点

`rollTo()` 会在点击时把日期滚到今天。页面如果一直停在前台，零点后标题和进度环也会自己更新：`aboutToAppear()` 把定时器对准下一次 00:00:02，到点调用 `rollTo()`。只刷新界面，不写盘。离开页面时清掉定时器。
