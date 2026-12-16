import Foundation

/// 应用里所有对外的地址与 App 间跳转，集中一处，方便核对。
enum AppLinks {
    static let xProfile = "https://x.com/Qgg1688"
    static let site = "https://qinjiasu.github.io/SimKeep/"
    static let privacy = "https://qinjiasu.github.io/SimKeep/privacy-policy.html"
    static let support = "https://qinjiasu.github.io/SimKeep/support.html"
    static let mail = "gegesuiyuan@gmail.com"

    static var mailto: URL? {
        URL(string: "mailto:\(mail)?subject=SimKeep%20Feedback")
    }

    /// 打开短信：收件人是运营商查询号码，正文预填查话费 / 查流量指令。
    static func sms(to hotline: String, body: String?) -> URL? {
        let number = Phone.digits(hotline)
        guard !number.isEmpty else { return nil }
        guard let text = body, !text.isEmpty else {
            return URL(string: "sms:\(number)")
        }
        let encoded = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? text
        return URL(string: "sms:\(number)&body=\(encoded)")
    }

    static func tel(_ hotline: String) -> URL? {
        let number = Phone.digits(hotline)
        guard !number.isEmpty else { return nil }
        return URL(string: "tel://\(number)")
    }

    static let weChat = URL(string: "weixin://")
    static let alipay = URL(string: "alipays://")
}
