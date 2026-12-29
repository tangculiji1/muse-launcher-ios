import SwiftUI
import WebKit

/// Mounts the currently active account's `WKWebView` inside a persistent container view
/// so switching accounts swaps subviews instantaneously without tearing down or reloading WebViews.
struct AccountWebViewContainer: UIViewRepresentable {
    /// 池里全部账号的 WebView（常驻挂载）+ 当前显示的那个。
    /// 真机反馈根因：旧版只挂当前一个，其余被 removeFromSuperview，
    /// 离窗 WKWebView 的 JS 定时器/websocket 被 WebKit 挂起、页面变 hidden，
    /// 预热等于白预热，切过去才现场重连，四个妹妹都等。
    /// 现在全部留在窗口里：当前 alpha=1 可点，其余 alpha=0 不可点但连接活着。
    /// 注意不能用 isHidden，hidden 会让 document.hidden=true 同样断连。
    let webViews: [WKWebView]
    let activeWebView: WKWebView?

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.backgroundColor = .clear
        return container
    }

    func updateUIView(_ container: UIView, context: Context) {
        let wanted = webViews
        // 移除已不在池里的
        for sub in container.subviews where !wanted.contains(where: { $0 === sub }) {
            sub.removeFromSuperview()
        }
        for wv in wanted {
            if wv.superview !== container {
                wv.removeFromSuperview()
                wv.scrollView.contentInsetAdjustmentBehavior = .never
                wv.scrollView.contentInset = .zero
                wv.translatesAutoresizingMaskIntoConstraints = false
                container.addSubview(wv)
                NSLayoutConstraint.activate([
                    wv.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                    wv.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                    wv.topAnchor.constraint(equalTo: container.topAnchor),
                    wv.bottomAnchor.constraint(equalTo: container.bottomAnchor)
                ])
            }
            let isActive = (wv === activeWebView)
            wv.alpha = isActive ? 1 : 0
            wv.isUserInteractionEnabled = isActive
            if isActive { container.bringSubviewToFront(wv) }
        }
    }
}

/// Dedicated sheet wrapper for OAuth / login popups sharing the parent account's `WKWebViewConfiguration`.
struct PopupWebViewSheet: View {
    let webView: WKWebView
    let title: String
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            AccountWebViewContainer(webViews: [webView], activeWebView: webView)
                .ignoresSafeArea(edges: .bottom)
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(action: onClose) {
                            Image(systemName: "xmark")
                        }
                    }
                }
        }
    }
}
