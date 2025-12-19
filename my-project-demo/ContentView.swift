//
//  ContentView.swift
//  my-project-demo
//
//  Created by Dannychou on 2025/12/19.
//

import SwiftUI
import WebKit

// WebView 結構體，用於在 SwiftUI 中顯示 WKWebView
struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var canGoBack: Bool
    let goBack: () -> Void
    
    // 創建 WKWebView
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true // 允許左右滑動返回
        return webView
    }
    
    // 更新 WebView 並載入 URL
    func updateUIView(_ webView: WKWebView, context: Context) {
        // 只在第一次載入時加載 URL，避免重複載入
        if webView.url == nil {
            let request = URLRequest(url: url)
            webView.load(request)
        }
        
        // 更新返回按鈕狀態
        DispatchQueue.main.async {
            canGoBack = webView.canGoBack
        }
    }
    
    // 創建 Coordinator 來處理 WebView 的導航事件
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView
        
        init(_ parent: WebView) {
            self.parent = parent
        }
        
        // 當導航完成時更新返回按鈕狀態
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.canGoBack = webView.canGoBack
        }
    }
}

struct ContentView: View {
    // 您可以在這裡修改要開啟的 URL
    let urlString = "http://192.168.0.104:3000"
    
    @State private var canGoBack = false
    @State private var webView: WKWebView?
    
    var body: some View {
        ZStack {
            if let url = URL(string: urlString) {
                WebView(url: url, canGoBack: $canGoBack) {
                    // 返回按鈕的動作
                    webView?.goBack()
                }
                .onAppear {
                    // 獲取 WKWebView 實例的引用
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let window = windowScene.windows.first,
                           let rootView = window.rootViewController?.view {
                            webView = findWebView(in: rootView)
                        }
                    }
                }
                .edgesIgnoringSafeArea(.all)
                
                // 懸浮返回按鈕
                if canGoBack {
                    VStack {
                        HStack {
                            Button(action: {
                                webView?.goBack()
                            }) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 50, height: 50)
                                    .background(Color.blue.opacity(0.8))
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)
                            }
                            .padding(.leading, 20)
                            .padding(.top, 60) // 避開狀態欄
                            
                            Spacer()
                        }
                        Spacer()
                    }
                }
            } else {
                Text("無效的 URL")
                    .foregroundColor(.red)
            }
        }
    }
    
    // 輔助函數：在視圖層次結構中找到 WKWebView
    private func findWebView(in view: UIView) -> WKWebView? {
        if let webView = view as? WKWebView {
            return webView
        }
        for subview in view.subviews {
            if let webView = findWebView(in: subview) {
                return webView
            }
        }
        return nil
    }
}

#Preview {
    ContentView()
}
