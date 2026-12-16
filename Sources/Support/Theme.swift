import SwiftUI

/// 运营商的青绿纸面与金色点缀：与 Mini-App 预览同一套颜色，深色模式另取一档。
///
/// 全部写成只读计算属性：既跟着系统的深浅色走，也不留下共享的可变状态。
enum Theme {
    // 纸面
    static var paper: Color { .adaptive(light: "EDF3F1", dark: "08120F") }
    static var paper2: Color { .adaptive(light: "E2EBE7", dark: "0E1C18") }
    static var card: Color { .adaptive(light: "FFFFFF", dark: "12211D") }
    static var card2: Color { .adaptive(light: "F5FAF8", dark: "172A25") }

    // 墨水
    static var ink: Color { .adaptive(light: "0E211D", dark: "E8F3EE") }
    static var ink2: Color { .adaptive(light: "3C534C", dark: "B6CCC4") }
    static var muted: Color { .adaptive(light: "6E847D", dark: "8AA198") }
    static var line: Color { .adaptive(light: "D4E0DB", dark: "263A34") }
    static var rule: Color { .adaptive(light: "E4ECE8", dark: "1E332D") }

    // 主青绿 / 金 / 状态
    static var teal: Color { .adaptive(light: "0B7A66", dark: "54D2B4") }
    static var teal2: Color { .adaptive(light: "0E9C82", dark: "7BE5CB") }
    static var tealSoft: Color { .adaptive(light: "E2F1ED", dark: "16342D") }
    static var gold: Color { .adaptive(light: "98701A", dark: "D8B25C") }
    static var goldSoft: Color { .adaptive(light: "F6EFDD", dark: "33281A") }
    static var ok: Color { .adaptive(light: "1C7A54", dark: "6AD3A4") }
    static var okSoft: Color { .adaptive(light: "E5F1EA", dark: "16302A") }
    static var amber: Color { .adaptive(light: "A9620A", dark: "E3A64C") }
    static var amberSoft: Color { .adaptive(light: "F8EEDD", dark: "33271A") }
    static var danger: Color { .adaptive(light: "B33A31", dark: "EE857A") }
    static var dangerSoft: Color { .adaptive(light: "F9E7E5", dark: "3A211E") }

    // 总览深卡（深青绿配金）
    static var heroTop: Color { Color(hex: "0F3B31") }
    static var heroMid: Color { Color(hex: "082019") }
    static var heroBottom: Color { Color(hex: "0B2A23") }
    static var heroText: Color { Color(hex: "F2FAF7") }
    static var heroMuted: Color { Color(hex: "9DBFB3") }
    static var heroGold: Color { Color(hex: "FFC46B") }
    static var heroTeal: Color { Color(hex: "6FE0C5") }

    // Pro 卡
    static var proTop: Color { Color(hex: "0C2E26") }
    static var proBottom: Color { Color(hex: "071914") }
    static var proText: Color { Color(hex: "E9F7F1") }
    static var proGold: Color { Color(hex: "D8B25C") }
    static var proGoldSoft: Color { Color(hex: "F2D391") }

    static let corner: CGFloat = 16

    static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}
