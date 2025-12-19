# 將 App 部署到 iPhone 13 Pro 的完整指南

## 前置準備

### 1. 需要的設備和軟件
- ✅ Mac 電腦（您已有）
- ✅ Xcode（您已安裝）
- ✅ iPhone 13 Pro
- ✅ Lightning 連接線（用於連接 iPhone 和 Mac）
- ✅ Apple ID（免費即可）

## 步驟一：連接 iPhone 到 Mac

1. 使用連接線將 iPhone 連接到 Mac
2. 在 iPhone 上點擊「信任此電腦」
3. 如果需要，輸入 iPhone 的密碼

## 步驟二：在 Xcode 中配置專案

### 1. 打開專案
- 在 Xcode 中打開 `my-project-demo.xcodeproj`

### 2. 選擇目標設備
- 在 Xcode 頂部工具欄中，點擊設備選擇器（默認可能顯示「Any iOS Device」或模擬器）
- 選擇您的 iPhone 13 Pro（連接後會顯示在列表中）

### 3. 配置簽名和團隊
1. 在左側導航欄選擇專案名稱 `my-project-demo`（藍色圖標）
2. 在中間欄選擇 `TARGETS` 下的 `my-project-demo`
3. 點擊頂部的 `Signing & Capabilities` 標籤
4. 勾選 `Automatically manage signing`（自動管理簽名）
5. 在 `Team` 下拉選單中：
   - 如果沒有看到您的 Apple ID，點擊 `Add Account...` 添加
   - 選擇您的 Apple ID 作為團隊

### 4. 修改 Bundle Identifier（如果需要）
- 如果出現簽名錯誤，可能需要修改 Bundle Identifier
- 在 `Signing & Capabilities` 下找到 `Bundle Identifier`
- 將其改為唯一的名稱，例如：`com.yourname.my-project-demo`

## 步驟三：在 iPhone 上啟用開發者模式

### iOS 16 及以上（包括您的 iPhone 13 Pro）
1. 在 iPhone 上打開「設定」
2. 進入「隱私權與安全性」
3. 滾動到底部，點擊「開發者模式」
4. 開啟開發者模式
5. 重新啟動 iPhone
6. 重啟後確認啟用開發者模式

## 步驟四：構建並運行到 iPhone

### 方法一：直接運行（開發測試）
1. 確保 Xcode 頂部選擇了您的 iPhone 13 Pro
2. 按下 `Command + R` 或點擊左上角的播放按鈕（▶️）
3. 等待編譯和安裝完成
4. **首次安裝需要信任開發者證書**：
   - 在 iPhone 上打開「設定」
   - 進入「一般」→「VPN 與裝置管理」
   - 點擊您的 Apple ID
   - 點擊「信任 [您的 Apple ID]」
5. 返回主畫面，打開 App

### 方法二：打包成 Archive（正式分發）

#### 僅供個人設備使用（免費 Apple ID）
```bash
# 在 Xcode 中：
1. 確保選擇 "Any iOS Device (arm64)" 作為目標
2. 選擇菜單：Product → Archive
3. 等待 Archive 完成
4. 在彈出的 Organizer 窗口中，選擇剛創建的 Archive
5. 點擊 "Distribute App"
6. 選擇 "Development"
7. 選擇 "App Thinning: None"
8. 點擊 "Next" 完成導出
```

#### 通過 TestFlight 分發（需要付費開發者帳號 $99/年）
如果您需要分享給其他人或進行更正式的測試：
1. 註冊 Apple Developer Program（$99/年）
2. 在 App Store Connect 創建 App 記錄
3. 在 Xcode 中選擇 Product → Archive
4. 選擇 "Distribute App" → "TestFlight & App Store"
5. 上傳到 App Store Connect
6. 通過 TestFlight 邀請測試人員

## 常見問題解決

### 問題 1：「無法驗證 App」
**解決方案**：
- 確保在 iPhone 的「設定」→「一般」→「VPN 與裝置管理」中信任了開發者證書

### 問題 2：「找不到開發團隊」
**解決方案**：
- 在 Xcode 中：Xcode → Settings → Accounts
- 添加您的 Apple ID
- 確保在專案設置中選擇了這個 Apple ID

### 問題 3：「Provisioning Profile 錯誤」
**解決方案**：
- 修改 Bundle Identifier 為唯一的名稱
- 確保勾選了 "Automatically manage signing"

### 問題 4：「開發者模式未啟用」
**解決方案**：
- 按照步驟三啟用開發者模式並重啟 iPhone

### 問題 5：免費 Apple ID 的限制
**限制**：
- App 只能在設備上保留 7 天，之後需要重新安裝
- 每個 Apple ID 最多只能在 3 台設備上安裝
- 某些功能（如推送通知）可能受限

**解決方案**：
- 每 7 天重新運行一次 App 到設備上
- 或者購買 Apple Developer Program ($99/年)

## 快速指令摘要

### 最簡單的方式（推薦新手）
1. 連接 iPhone 到 Mac
2. 在 Xcode 中打開專案
3. 在頂部選擇您的 iPhone
4. 按 `Command + R` 運行
5. 在 iPhone 上信任開發者證書
6. 完成！

## 注意事項

⚠️ **重要**：您的 App 使用了 WebKit 加載網頁，請確保：
- iPhone 連接到互�網
- 目標網址 `https://ghdev.jh5game.com/login/` 可以正常訪問
- 如果網站有特殊要求（如 cookie、認證等），可能需要額外配置

## 如何移除已安裝的 App

### 方法一：直接在 iPhone 上刪除（最簡單）

#### iOS 13 及以上版本
1. 在主畫面找到「my-project-demo」App 圖標
2. **長按** App 圖標
3. 點擊「移除 App」或「刪除 App」
4. 選擇「刪除 App」
5. 確認刪除

#### 替代方法
1. 長按 App 圖標直到開始抖動
2. 點擊左上角的「-」或「×」按鈕
3. 點擊「刪除」
4. 按 Home 鍵或向上滑動完成

### 方法二：通過設定移除

1. 打開 iPhone 的「設定」
2. 進入「一般」→「iPhone 儲存空間」
3. 滾動找到「my-project-demo」
4. 點擊進入
5. 點擊「刪除 App」
6. 確認刪除

### 方法三：通過 Xcode 移除（當 iPhone 連接到 Mac 時）

1. 將 iPhone 連接到 Mac
2. 打開 Xcode
3. 選擇菜單：Window → Devices and Simulators
4. 在左側選擇您的 iPhone 13 Pro
5. 在「Installed Apps」列表中找到「my-project-demo」
6. 點擊該 App，然後點擊下方的「-」按鈕
7. 確認刪除

### 完全清理開發者證書（如果需要）

如果您想要完全移除開發者配置：
1. 在 iPhone 上打開「設定」
2. 進入「一般」→「VPN 與裝置管理」
3. 找到您的 Apple ID 證書
4. 點擊「刪除描述檔」或「移除」

⚠️ **注意**：刪除證書後，所有使用該證書安裝的 App 都將無法運行。

## 後續開發

每次修改代碼後：
1. 確保 iPhone 仍然連接
2. 按 `Command + R` 重新構建和安裝
3. App 會自動更新到最新版本

### 開發提示
- 不需要每次都刪除舊版本，Xcode 會自動覆蓋更新
- 如果遇到問題，可以先刪除 App 再重新安裝
- 修改代碼後直接運行即可，Xcode 會處理更新

---

**祝您開發順利！** 🎉

如有問題，請參考 [Apple 官方文檔](https://developer.apple.com/documentation/)
