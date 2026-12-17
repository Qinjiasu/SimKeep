import SafariServices
import SwiftUI
import UIKit

/// 一个待分享的文件（导出的 CSV）。
struct SharePayload: Identifiable {
    let id = UUID()
    let url: URL
}

/// 用系统分享面板把 CSV 交出去：存文件、发微信、发邮件都由用户自己选。
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

/// 一段文字（偶尔配一张图）交给系统分享面板：发微信、发短信、发邮件都由用户自己选。
struct ShareItems: Identifiable {
    let id = UUID()
    let items: [Any]
}

struct ActivityShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

/// 一个要在应用内 Safari 打开的网址。
struct SafariTarget: Identifiable {
    let id = UUID()
    let url: URL
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let configuration = SFSafariViewController.Configuration()
        configuration.entersReaderIfAvailable = false
        configuration.barCollapsingEnabled = true
        let controller = SFSafariViewController(url: url, configuration: configuration)
        controller.preferredControlTintColor = UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? "54D2B4" : "0B7A66")
        }
        controller.dismissButtonStyle = .close
        return controller
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
