# SimKeep · 多号在网与话费流量管家

集中管理名下多张手机卡（中国移动 / 联通 / 电信 / 广电、香港 CMHK / CSL / 3HK 等）的
**话费余额、剩余流量、月租与保号日**，余额过低或保号临期时用系统本地通知提醒你。

- Bundle ID：`com.qgg.simkeep` · SKU：`com-qgg-simkeep`
- 定价：免费版可管 2 个号码；Pro `¥8.00 / $0.99` 非消耗型内购（终身买断、支持家人共享）
- 内购 ID：`com.qgg.simkeep.pro.lifetime`
- 常驻入口：`𝕏 @Qgg1688`（设置页、首页底部、关于页）
- 落地页：<https://qinjiasu.github.io/SimKeep/>

## 它做什么

| 页面 | 内容 |
| --- | --- |
| 号码 | 总剩余话费（分币种）、号码总数、需关注、剩余流量合计；筛选（全部 / 需关注 / 国内 / 香港海外）；每张卡一张卡面：余额与警戒线、流量进度条、月租与下次扣费 / 保号日、绑定用途 |
| 提醒 | 低余额、待保号、已停机三组清单；Pro 的本地提醒开关与已排定条数 |
| 设置 | Pro 状态与恢复购买、提醒开关、CSV 导出（Pro）、恢复示例 / 清空、隐私与支持、@Qgg1688 |

每张卡三个动作：

1. **记一笔**：只更新余额与剩余流量（带 ±1 / ±5 / ±10 快捷按钮）。
2. **查余额**：国内卡给出运营商公开的查询短信指令（移动 `YE`、联通 `CXHF`、电信 `102`、广电 `CXHF`）与热线 `10086 / 10010 / 10001 / 10099`，可一键预填短信或拨号；港澳卡指路官方 App / 官网。
3. **充值**：只把号码复制到剪贴板并尝试打开微信 / 支付宝，付款在官方页面完成。

## 边界：不碰钱、不碰密码

- 结构上就没有银行卡、信用卡、支付密码、运营商服务密码字段；
- 不联网、不需要账号、没有分析 SDK；
- 查询只发运营商公开短信、拨公开热线、开官网，不读取运营商回复；
- 充值不代付，App 没有收款能力。

## 工程

```
SimKeep/
├── project.yml                  # XcodeGen
├── Sources/
│   ├── SimKeepApp.swift
│   ├── Models/                  # SimCard / Carrier / Currency / DemoCards
│   ├── Services/                # CardStore / StoreManager / NotificationScheduler / CSVExporter
│   ├── Support/                 # Theme / ColorHex / Formatters / AppLinks
│   └── Views/                   # ContentView / Cards / Alerts / Pro / Settings / Common
├── Resources/                   # Info.plist / Assets.xcassets / AppIcon-1024.png / SimKeep.storekit
├── docs/                        # GitHub Pages：首页 / 隐私政策 / 支持
└── .github/workflows/build.yml  # macos-15 无签名编译
```

本机需要 Xcode 26 + XcodeGen：

```bash
brew install xcodegen
xcodegen generate
open SimKeep.xcodeproj
```

云端只做无签名编译验证（`CODE_SIGNING_ALLOWED=NO`），签名与上传走
`ios-apps/ValuesCalc/scripts/release_all.sh` 那条统一链路。

## 出厂标配：白天 / 晚上 · 自愿分享（2026-12-17）

- **白天 / 晚上**：主页顶栏右上角一颗 ☀️ / 🌙 一键切换（亮着显示月亮，暗着显示太阳）；设置页「外观」另有「跟随系统 / 白天 / 晚上」三段选择。选择记在本机 `UserDefaults`（`simkeep.appearance`），根视图用 `.preferredColorScheme` 落地，弹层通过 `appAppearance()` 同步。
- **分享**：设置页「推荐给朋友」调系统分享面板，带一句亮点、官网与 `𝕏 @Qgg1688`；新增号码或记一笔后，主页递上一张可关掉的分享卡（`Invite.afterSavingCard`，最多每 3 天露面一次）。
- **审核红线**：分享纯自愿，不做「分享才能解锁次数 / 功能」的诱导，额度与提醒都与分享无关。

## 数据与隐私

号码台账写在 `UserDefaults`（key `simkeep.cards.v1`）里，只在本机；卸载即删除。
CSV 导出写到临时目录再由用户选择分享去向。详见
[docs/privacy-policy.html](docs/privacy-policy.html)。

## 许可

私有项目，未授权转载。© 2026 xiangqin cao
