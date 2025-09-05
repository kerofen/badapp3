# Badminton Scorer - オフラインバドミントンスコアラーアプリ

完全オフラインで動作するAndroid専用バドミントンスコアラーアプリです。

## 特徴

- 🏸 シングルス/ダブルス両対応
- 🎙️ 音声認識によるスコア入力（Vosk）
- 🔊 TTS音声アナウンス
- 📱 完全オフライン動作
- 🌏 日本語/英語対応
- 📊 試合履歴・統計機能
- 👥 選手データ管理

## 技術スタック

- Flutter 3.22+ / Dart 3.4+
- Riverpod (状態管理)
- Drift (ローカルDB)
- Vosk (音声認識)
- flutter_tts (音声合成)
- GoRouter (ルーティング)

## セットアップ

### 必要要件

- Flutter SDK 3.22以上
- Android SDK (minSdk 26)
- Android Studio / VS Code

### インストール手順

1. リポジトリをクローン
```bash
git clone https://github.com/yourusername/badminton_scorer.git
cd badminton_scorer
```

2. 依存関係をインストール
```bash
flutter pub get
```

3. コード生成を実行
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. アプリを実行
```bash
flutter run
```

### 音声認識の設定（オプション）

音声認識を使用する場合は、Voskモデルをダウンロードして配置する必要があります：

1. [Vosk Models](https://alphacephei.com/vosk/models)から日本語/英語モデルをダウンロード
2. `assets/models/ja/`および`assets/models/en/`に配置

## 使用方法

### 新規試合の開始

1. ホーム画面で「新規試合」をタップ
2. シングルス/ダブルスを選択
3. ルール設定（最大ゲーム数、ポイント数、デュースなど）
4. 選手情報を入力
5. 「試合開始」をタップ

### スコア記録

- 大きな「+1」ボタンでスコア追加
- 音声コマンドでのスコア入力（設定で有効化）
- 取り消し/やり直し機能
- 11点で自動インターバル表示

### 音声コマンド（日本語）

- 得点：「Aポイント」「B加点」
- 取り消し：「取り消し」「アンドゥ」
- やり直し：「やり直し」「リドゥ」
- ローテーション：「ローテーション」「入れ替え」

## ビルド

### APKビルド

```bash
flutter build apk --release
```

### App Bundleビルド

```bash
flutter build appbundle --release
```

## ライセンス

MIT License

## 貢献

プルリクエストを歓迎します。大きな変更の場合は、まずissueを開いて変更内容を議論してください。