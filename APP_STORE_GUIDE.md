# SimKeep · App Store 上架指南

本文件是 SimKeep 的商店元数据、内购与提审备注底稿；后台标识一览见
`memory/topics/ios-app-matrix/docs/app-store-connect.md`。

## 1. 后台标识

| 项 | 值 |
| --- | --- |
| App 名称 | SimKeep |
| Bundle ID | `com.qgg.simkeep` |
| SKU | `com-qgg-simkeep` |
| 主语言 | 简体中文（zh-Hans） |
| 版本 | `1.0.0`（build `1`） |
| 内购 | `com.qgg.simkeep.pro.lifetime`，非消耗型，`$0.99` / 国区 `¥8.00`，家人共享 |
| 描述文件 | `SimKeep AppStore`（`IOS_APP_STORE`，证书 `388TD3UDKT`） |
| 隐私政策 | https://qinjiasu.github.io/SimKeep/privacy-policy.html |
| 支持页 | https://qinjiasu.github.io/SimKeep/support.html |
| 营销页 | https://qinjiasu.github.io/SimKeep/ |

## 2. 商店文案

**副标题（30 字内）**
> 多号话费流量与保号日管家

**推广文本（170 字内）**
> 名下几张卡，话费还剩多少、哪天要保号？SimKeep 把余额、流量、月租和保号日排成一屏，低余额与临期自动提醒。查余额只走运营商官方短信与热线，充值在微信 / 支付宝官方页面完成——不采集银行卡，不碰任何密码。

**描述**

> SimKeep 是一本多号台账，专治「哪张卡快没钱了、哪张卡哪天要保号」。
>
> · 一屏总览：总剩余话费（分币种）、号码总数、需关注张数、剩余流量合计
> · 一张卡一张卡面：话费余额与警戒线、剩余流量进度条、月租、下次扣费 / 保号日、绑定用途备忘
> · 记一笔：余额与流量都能 ±1 / ±5 / ±10 快改，改完自动记下更新时间
> · 查余额：国内卡一键预填运营商查询短信（移动 YE、联通 CXHF、电信 102、广电 CXHF）或拨 10086 / 10010 / 10001 / 10099；香港与海外卡指路官方 App 与官网
> · 充值：只把号码复制给你，微信 / 支付宝官方页面付款，SimKeep 不收钱、不存卡
> · 本地提醒（Pro）：保号日前 3 天、1 天与当天早上各提醒一次；余额低于警戒线次日上午提醒
> · CSV 导出（Pro）：带 BOM 的 UTF-8，Excel / Numbers 双击就开
>
> 边界说清楚：SimKeep 没有账号、不联网、没有广告与分析 SDK；它不采集、也不存储任何银行卡、信用卡、支付密码或运营商服务密码——App 里根本没有这些字段。
>
> 免费版可管理 2 个号码。Pro 是 ¥8.00 / $0.99 的一次性买断（不是订阅），解锁不限号码、本地提醒与 CSV 导出，支持家人共享。

**关键词（100 字符内）**
> 手机卡,话费,余额,流量,保号,副卡,香港卡,提醒,月租,sim,multi sim,balance

**分类**：工具（Utilities）· 次要分类：财务（Finance）
**年龄分级**：4+
**版权**：© 2026 xiangqin cao

## 3. 内购配置

1. App Store Connect → 该 App → 「App 内购买项目」→ 新建：
   - 类型：**非消耗型**
   - 产品 ID：`com.qgg.simkeep.pro.lifetime`
   - 参考名称：`SimKeep Pro Lifetime`
   - 价格：`$0.99`（美区价点，国区自动 `¥8.00`）
   - 家人共享：**开启**
   - 显示名称（zh-Hans）：`SimKeep Pro 终身买断`
   - 描述（zh-Hans）：`解锁不限数量的号码、低余额与保号临期本地提醒，以及号码台账 CSV 导出`
2. 上传内购审核截图（付费墙页）。
3. 可用地区：全部 175 个地区，包含新地区。

本地调试用 `Resources/SimKeep.storekit`（同一产品 ID，`$0.99`，家人共享）。

## 4. 截图与预览

6.9 英寸（iPhone 17 Pro Max / 16 Pro Max）至少 3 张：

1. 号码页总览（总剩余话费 + 三张卡）
2. 单卡卡面（余额、流量条、保号日、三个动作）
3. 查余额页（短信指令 + 热线）
4. 提醒页（低余额 / 待保号清单）
5. Pro 付费墙（`¥8.00 / $0.99 终身版 · 一次买断`）

真机录屏：号码页 → 记一笔 → 查余额 → 充值页 → 付费墙，一段 30–60 秒即可应付
`Guideline 2.1` 的例行核查。

## 5. 隐私问卷（App Privacy）

- **不收集任何数据**（Data Not Collected）。
- 隐私政策 URL 用上表地址；支持 URL 同上。
- 补充说明：App 只在用户点击时打开短信 / 电话 / 浏览器 / 微信 / 支付宝，自身不发网络请求。

## 6. 审核备注（App Review Information）

> SimKeep 是一本纯本地的多号台账，不联网、无账号。
> 1) 首页三条「示例号码」仅用于展示卡面；可在「设置 → 清空所有号码」一键删除，也可直接删除单个。
> 2) 「查余额」只提供运营商公开的查询短信指令与客服热线，点击后由系统短信 / 电话 App 发送或拨出，App 不读取运营商回复，也不需要服务密码。
> 3) 「充值」只把号码复制到剪贴板并尝试打开微信 / 支付宝，付款在它们的官方页面完成；App 不采集银行卡、支付密码，也没有支付能力。
> 4) Pro 是 ¥8.00 / $0.99 的一次性非消耗型内购（`com.qgg.simkeep.pro.lifetime`），免费版 2 个号码，Pro 不限号码并解锁本地提醒与 CSV 导出。付费墙内「恢复购买」可用。
> 5) 通知仅用于保号临期与低余额提醒，全部由 `UNUserNotificationCenter` 在本机排定。

## 7. 常见驳回与应对

| 可能的问题 | 应对 |
| --- | --- |
| `2.1` Information Needed（例行） | 附真机录屏 + 上面那段审核备注，说明「示例数据可删」 |
| `5.1.1` 隐私说明不清 | 隐私政策已写明「不收集任何数据」，问卷选 Data Not Collected |
| `2.3.1` 隐藏功能 | App 里没有跳转外部支付的入口，充值只复制号码，说明已写进备注 |
| 内购审核截图缺失 | 先在付费墙截图，再在被拒的内购上补传 |

## 8. 构建与签名

1. 云端无签名编译验证：`.github/workflows/build.yml`（`macos-15` + XcodeGen + `xcodebuild build`）。
2. 正式签名与上传：走 `ios-apps/ValuesCalc/scripts/release_all.sh` 的统一链路
   （`Apple Distribution` 证书 `388TD3UDKT` + 描述文件 `SimKeep AppStore`）。
3. `xcrun altool` 上传即使失败也可能返回退出码 0，务必解析日志里的真实结果。
