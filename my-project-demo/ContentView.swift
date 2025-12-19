//
//  ContentView.swift
//  my-project-demo
//
//  Created by Dannychou on 2025/12/19.
//

import SwiftUI
import WebKit

// 自定義 WKScriptMessageHandler 來捕捉 console.log
class ConsoleLogHandler: NSObject, WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "console" {
            if let body = message.body as? [String: Any] {
                let level = body["level"] as? String ?? "log"
                let message = body["message"] as? String ?? ""
                let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
                print("🌐 [\(timestamp)] Console.\(level): \(message)")
            }
        }
    }
}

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
        
        // 設定 JavaScript 注入以捕捉 console 輸出
        let userContentController = webView.configuration.userContentController
        userContentController.add(ConsoleLogHandler(), name: "console")
        
        // 注入 JavaScript 代碼來攔截 console.log
        let consoleScript = """
        (function() {
            const originalLog = console.log;
            const originalWarn = console.warn;
            const originalError = console.error;
            const originalInfo = console.info;
            
            console.log = function(...args) {
                const message = args.map(arg => {
                    try {
                        return typeof arg === 'object' ? JSON.stringify(arg) : String(arg);
                    } catch (e) {
                        return String(arg);
                    }
                }).join(' ');
                window.webkit.messageHandlers.console.postMessage({level: 'log', message: message});
                originalLog.apply(console, args);
            };
            
            console.warn = function(...args) {
                const message = args.map(arg => {
                    try {
                        return typeof arg === 'object' ? JSON.stringify(arg) : String(arg);
                    } catch (e) {
                        return String(arg);
                    }
                }).join(' ');
                window.webkit.messageHandlers.console.postMessage({level: 'warn', message: message});
                originalWarn.apply(console, args);
            };
            
            console.error = function(...args) {
                const message = args.map(arg => {
                    try {
                        return typeof arg === 'object' ? JSON.stringify(arg) : String(arg);
                    } catch (e) {
                        return String(arg);
                    }
                }).join(' ');
                window.webkit.messageHandlers.console.postMessage({level: 'error', message: message});
                originalError.apply(console, args);
            };
            
            console.info = function(...args) {
                const message = args.map(arg => {
                    try {
                        return typeof arg === 'object' ? JSON.stringify(arg) : String(arg);
                    } catch (e) {
                        return String(arg);
                    }
                }).join(' ');
                window.webkit.messageHandlers.console.postMessage({level: 'info', message: message});
                originalInfo.apply(console, args);
            };
        })();
        """
        
        let userScript = WKUserScript(source: consoleScript, injectionTime: .atDocumentStart, forMainFrameOnly: true)
        userContentController.addUserScript(userScript)
        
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
    @State private var urlString = ""
    @State private var currentURL: URL?
    @State private var canGoBack = false
    @State private var webView: WKWebView?
    @State private var isWebViewLoaded = false
    @State private var recentURLs: [String] = []
    
    private let recentURLsKey = "RecentURLs"
    
    var body: some View {
        ZStack {
            if let url = currentURL {
                // 網頁已載入，顯示 WebView
                WebView(url: url, canGoBack: $canGoBack) {
                    webView?.goBack()
                }
                .onAppear {
                    isWebViewLoaded = true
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
                
                // 懸浮按鈕 - 網頁載入後就顯示，統一放在左上角往下 200px
                if isWebViewLoaded {
                    VStack(alignment: .leading, spacing: 12) {
                        // 上方：返回上一頁按鈕（只在有瀏覽歷史時顯示）
                        if canGoBack {
                            Button(action: {
                                webView?.goBack()
                            }) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 40, height: 40)
                                    .background(Color.blue.opacity(0.8))
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)
                            }
                        }
                        
                        // 下方：關閉網頁，返回 URL 輸入界面按鈕（始終顯示）
                        Button(action: {
                            currentURL = nil
                            isWebViewLoaded = false
                            canGoBack = false
                            webView = nil
                        }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 40, height: 40)
                                .background(Color.red.opacity(0.8))
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)
                        }
                        
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, 20)
                    .padding(.top, 200)
                }
            } else {
                // 顯示 URL 輸入界面
                VStack(spacing: 20) {
                    Text("輸入網址")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    TextField("例如: https://www.example.com", text: $urlString)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()
                        .autocapitalization(.none)
                        .keyboardType(.URL)
                    
                    Button(action: openURL) {
                        Text("開啟")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(8)
                    }
                    .padding()
                    
                    // 最近輸入的 URL 列表
                    if !recentURLs.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("最近輸入的連結")
                                    .font(.headline)
                                
                                Spacer()
                                
                                Button(action: clearRecentURLs) {
                                    Text("清除")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                            }
                            
                            ScrollView {
                                VStack(spacing: 8) {
                                    ForEach(recentURLs, id: \.self) { url in
                                        Button(action: {
                                            urlString = url
                                            openURL()
                                        }) {
                                            HStack {
                                                Image(systemName: "globe")
                                                    .foregroundColor(.blue)
                                                
                                                Text(url)
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                    .foregroundColor(.primary)
                                                
                                                Spacer()
                                            }
                                            .padding(10)
                                            .background(Color(UIColor.secondarySystemBackground))
                                            .cornerRadius(6)
                                        }
                                    }
                                }
                            }
                            .frame(maxHeight: 150)
                        }
                        .padding()
                        .background(Color(UIColor.tertiarySystemBackground))
                        .cornerRadius(8)
                        .padding()
                    }
                    
                    Spacer()
                }
                .padding()
                .onAppear {
                    loadRecentURLs()
                }
            }
        }
    }
    
    private func loadRecentURLs() {
        if let savedURLs = UserDefaults.standard.array(forKey: recentURLsKey) as? [String] {
            recentURLs = savedURLs
        }
    }
    
    private func saveRecentURL(_ url: String) {
        // 移除重複的 URL
        recentURLs.removeAll { $0 == url }
        
        // 添加到開頭
        recentURLs.insert(url, at: 0)
        
        // 只保留最近 5 筆
        if recentURLs.count > 5 {
            recentURLs = Array(recentURLs.prefix(5))
        }
        
        // 保存到 UserDefaults
        UserDefaults.standard.set(recentURLs, forKey: recentURLsKey)
    }
    
    private func clearRecentURLs() {
        recentURLs = []
        UserDefaults.standard.removeObject(forKey: recentURLsKey)
    }
    
    private func openURL() {
        var urlToOpen = urlString.trimmingCharacters(in: .whitespaces)
        
        // 如果 URL 不以 http:// 或 https:// 開頭，自動添加 https://
        if !urlToOpen.hasPrefix("http://") && !urlToOpen.hasPrefix("https://") {
            urlToOpen = "https://" + urlToOpen
        }
        
        if let url = URL(string: urlToOpen) {
            // 保存到最近輸入的 URL 列表
            saveRecentURL(urlToOpen)
            currentURL = url
        } else {
            // 顯示錯誤提示
            print("無效的 URL")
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
