# 我的待辦 — Flutter Todo App

一個設計風格接近原生 iOS 的待辦事項 App，使用 Flutter 建構。

## 功能特色

- **主畫面**：今日進度條、分類篩選標籤、待辦 / 已完成分區顯示
- **任務卡片**：向左滑動刪除、長按顯示選單、點圓圈勾選（含觸覺回饋）
- **新增任務**：分類選擇、日期時間選擇器、重複規律設定
- **資料持久化**：使用 `shared_preferences` 儲存，關閉 App 後資料不消失
- **設計風格**：白卡片、圓角、藍色系，接近原生 iOS 視覺

## 專案結構

```
todo_app/
├── lib/
│   ├── main.dart                    # 入口、主題設定
│   ├── models/
│   │   └── task.dart                # 任務資料模型
│   ├── providers/
│   │   └── task_provider.dart       # 狀態管理（Provider）
│   ├── screens/
│   │   ├── home_screen.dart         # 主畫面
│   │   └── add_task_screen.dart     # 新增任務畫面
│   └── widgets/
│       └── task_card.dart           # 任務卡片元件
├── pubspec.yaml
└── README.md
```

## 執行步驟

### 前置需求

- Flutter SDK 3.x 以上
- Dart SDK 3.0 以上
- Android Studio / Xcode（依目標平台）

### 安裝與執行

```bash
# 進入專案目錄
cd todo_app

# 安裝相依套件
flutter pub get

# 執行（連接裝置或模擬器後）
flutter run
```

### 建置 APK（Android）

```bash
flutter build apk --release
```

### 建置 iOS

```bash
flutter build ios --release
```

## 使用套件

| 套件 | 版本 | 用途 |
|------|------|------|
| `provider` | ^6.1.1 | 狀態管理 |
| `shared_preferences` | ^2.2.2 | 本地資料儲存 |
| `flutter_slidable` | ^3.1.0 | 滑動刪除手勢 |
| `intl` | ^0.19.0 | 日期格式化（中文） |
| `uuid` | ^4.3.3 | 任務唯一 ID 生成 |

## 後續可擴充功能

1. **本地通知推送** — 使用 `flutter_local_notifications`
2. **深色模式** — 擴充 ThemeData darkTheme
3. **任務編輯** — 點擊任務進入編輯畫面
4. **Widget 小工具** — 主畫面快速查看今日任務
5. **雲端同步** — 整合 Firebase Firestore
