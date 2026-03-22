# Usher

**日本語** | [English](README.md)

Usher はファイルの関連付けを確認・変更できる macOS アプリです。
各ファイルタイプにどのアプリが割り当てられているかを確認し、デフォルトのアプリをすばやく変更できます。

## スクリーンショット

<p align="center">
  <img src="./assets/screenshot-main.png" alt="Usher スクリーンショット" width="750">
</p>

## インストール

```bash
brew tap soheik/tap
brew install --cask usher
```

## 機能

- ファイル拡張子をカテゴリ別に表示
- 各ファイルタイプに現在割り当てられているアプリを確認
- ファイルタイプのデフォルトアプリを変更
- **Set all to...** でカテゴリ内のすべての拡張子を一括で同じアプリに設定
- **Replace all with...** で特定のアプリが担当するすべての拡張子を別のアプリにまとめて置き換え
- 多様なファイルタイプ（開発者向けフォーマットを含む）に対応したアプリを検索
- 一般的な拡張子から開発者向け拡張子まで幅広くサポート：
  - ドキュメント
  - 画像
  - 動画
  - 音声
  - アーカイブ
  - コードファイル
  - Web ファイル
  - 設定ファイル
  - データファイル
- Rust、Go、Java、C/C++、JSX、TSX、Vue、Svelte、SCSS、TOML、SQL、Terraform などの拡張子にも対応

## アプリが開けない場合

ダウンロード後、初回に起動すると「"Usher.app" は開いていません」というダイアログが表示されます。

**「完了」をクリックしてダイアログを閉じ、以下の手順で開いてください。**

1. **システム設定** → **プライバシーとセキュリティ** を開く
2. 「"Usher.app" がブロックされました」の横にある **「このまま開く」** をクリック
3. ダイアログが表示されるので **「このまま開く」** をクリック

この手順は初回のみ必要です。

## 仕組み

Usher は macOS の Launch Services API を直接使用してファイル関連付けの設定を読み書きします。

- `LSCopyDefaultRoleHandlerForContentType` — 現在のデフォルトハンドラを取得
- `LSCopyAllRoleHandlersForContentType` — 利用可能なハンドラの一覧を取得
- `LSSetDefaultRoleHandlerForContentType` — 新しいデフォルトハンドラを設定

## Credits

Based on file-open-with by Randy Miller, licensed under MIT.
Modified and maintained by soheik.
