# DocDD (Document-Driven Development) Workflow

AIエージェント（Codex CLI）を活用し、**「仕様書を起点に実装し、実装の結果で仕様書を育て続ける」** ためのドキュメント駆動開発（DocDD）スキルセットです。

`Plan` → `Work` → `Finish` の3フェーズを厳格なガードレールと機械的な構造検証で強制することで、**開発を回すたびに `docs/` の精度と網羅性が自然に高まるループ**を構築します。

```text
       ┌───────────────────────────────────────────────────┐
       │                                                   │
       ▼                                                   │
  [ docs/ ]  ──(1. 2ホップ探索で参照)──▶  [ $ddd-plan ]     │
  (最新の真実)                             計画・副作用検証   │
       ▲                                       │           │
       │                                (Status: Ready)    │
(4. 仕様を蒸留・上書き)                          ▼           │
(   孤立ファイルを機械検証)                [ $ddd-work ]     │
       │                                実装・log.md同期    │
       │                                       │           │
  [ $ddd-finish ]  ◀─────(Status: Done)────────┘           │
  PR下書き(pr-draft.md)生成                                 │
       │                                                   │
       └──────────(次のタスクの起点になる)──────────────────┘
```

---

## Quick Start

導入したいリポジトリのルートディレクトリで、以下の4ステップを実行してください。

> **前提:** 本スキルセットは `check_docs.sh` 等の参照パスを安定させるため、**プロジェクトスコープ（`.agents/skills/`）への導入**を前提としています。

### 1. スキルのインストール
GitHub CLI（`gh`）を使って、3つのスキルを一括インストールします。

```bash
gh skill install <owner>/<repo> --all --agent codex
chmod +x .agents/skills/ddd-finish/scripts/check_docs.sh
```

<details>
<summary>ZIPファイルや手動で配置する場合</summary>

本リポジトリの `skills/` 配下を、導入先リポジトリの `.agents/skills/` へコピーし、検証スクリプトに実行権限を付与してください。
```bash
mkdir -p .agents
cp -r path/to/skills .agents/
chmod +x .agents/skills/ddd-finish/scripts/check_docs.sh
```
</details>

### 2. 作業ディレクトリの除外と `docs/` 初期構造の作成
作業中の一時ファイル（`ddd/planning/`）を Git 管理外にし、`docs/` の3カテゴリとインデックス（`README.md`）を作成します。

```bash
# 作業用ディレクトリを .gitignore に追加
echo "ddd/planning/" >> .gitignore

# docs/ の初期構造を作成
mkdir -p docs/design docs/feature docs/devops

cat << 'EOF' > docs/README.md
# Documentation Index

このディレクトリはプロダクトの最新仕様・設計・運用情報を管理します。
個別ファイル名はここに記載せず、各カテゴリの `README.md` を参照してください。

- [design/README.md](./design/README.md) : 基本設計思想、パッケージ構成、技術選定（ADR）
- [feature/README.md](./feature/README.md) : アプリケーションが提供する機能仕様
- [devops/README.md](./devops/README.md) : 監視、運用、デプロイ、環境構築手順
EOF

for cat in design feature devops; do
  cat << EOF > "docs/${cat}/README.md"
# ${cat} Index

| ドキュメント | 概要（1行要約） |
| :--- | :--- |
| （ファイル追加時に必ずここへリンクと1行要約を追記すること） | |
EOF
done
```

### 3. `AGENTS.md` への追記
リポジトリルートの `AGENTS.md` に以下を追記します（ファイルが無ければ新規作成してください）。

```markdown
# Project Rules & DDD Workflow

## Development Workflow (DDD)
すべての機能開発・仕様変更・リファクタリングは以下の3フェーズで進めること。

1. **Plan (`$ddd-plan`):** 実装前に必ず計画を立て、`plan.md` が `Status: Ready` になるまでソースコードを一切編集してはならない。
2. **Work (`$ddd-work`):** 承認済みの `plan.md` に基づいて実装し、`log.md` を更新しながら進める。中断後の再開もこのスキルを使う。
3. **Finish (`$ddd-finish`):** 実装完了後、`docs/` へ仕様を蒸留・反映し、構造検証をパスした上でPR下書き（`pr-draft.md`）を作成する。

## Documentation Rules (`docs/`)
- `docs/` 配下は `design/`（基本設計思想）、`feature/`（機能仕様）、`devops/`（監視・運用）の3カテゴリのみとする。
- ドキュメントを読む際は、必ず `docs/README.md` → 該当カテゴリの `README.md` → 対象ファイルの2ホップで探索すること。
- ドキュメントとソースコードに矛盾がある場合、現状の動作はソースコードを正としつつ、ドキュメントの陳腐化を `plan.md` に記録すること。

## 必須実装制約 (Mandatory Constraints)
※横断的でLinterでは防げないルールのみ1行＋詳細リンクで記載する（肥大化防止のため10〜15項目以内を目安とする）。
```

### 4. 動作確認
構造検証スクリプトを実行し、`OK` が出ればセットアップ完了です。

```bash
bash .agents/skills/ddd-finish/scripts/check_docs.sh
# -> OK: docs/ structure and index links are valid.
```

---

## 日常の開発フロー（使い方）

Codex CLI を起動し、フェーズごとに `$` 付きでスキルを呼び出します。

### Phase 1: 計画を立てる（`$ddd-plan`）
作業ブランチを切ったあと、やりたいことを投げます。

```text
$ddd-plan ログインAPIにレート制限を追加したい
```

* **ガードレール:** `plan.md` が `Status: Ready` になるまでソースコードの編集は一切禁止されます。
* **6観点の副作用チェック:** 既存波及・異常系/並行処理・データ互換性・パフォーマンス・セキュリティ・運用/依存関係のすべてを検証します。
* **Hard Gate:** `TBD` の残存や未解決の副作用がある限り、承認はリジェクトされます。

### Phase 2: 実装する・再開する（`$ddd-work`）
計画が `Status: Ready` になったら実装に移ります。

```text
$ddd-work ddd/planning/20261213-add-rate-limit/
```

* **セッション分離の推奨:** `$ddd-plan` の壁打ちが長引いた場合は、`$ddd-work` へ移るタイミングでセッションをリセットすると精度が安定します。
* **正確な再開:** 中断後に別セッションで同じコマンドを打つと、`plan.md`・`log.md`・`git diff` を自動突合し、ズレを補正してから `Next Action` に着手します。
* 全タスクと完了条件・副作用の検証が通ると `Status: Done` になります。

### Phase 3: 仕様の蒸留とPR下書き生成（`$ddd-finish`）
実装が完了したら仕上げを行います。

```text
$ddd-finish ddd/planning/20261213-add-rate-limit/
```

1. **仕様の蒸留:** `plan.md` と `git diff` から最新の仕様を `docs/` へ上書き反映します（新規の `docs/feature/` は「共通骨格＋API/Batch/Worker選択式」テンプレートを使用）。
2. **構造検証:** `check_docs.sh` を自動実行し、規定外ディレクトリや孤立ファイルがないことを保証します。
3. **PR下書き生成:** `ddd/planning/<task-dir>/pr-draft.md` を生成します。`plan.md` で「受容」した副作用や運用上の注意点も自動で抽出されます。
4. **PR作成:** 出力されたコマンド（またはブラウザへのコピペ）で人間が PR を作成し、マージ後に `ddd/planning/<task-dir>/` を削除して完了です。

```bash
gh pr create --title "<PRタイトル案>" --body-file ddd/planning/<task-dir>/pr-draft.md
```

---

## 既存システムへの導入方針（オンデマンド育成）

既存システムに対して全機能の仕様書を一括作成する必要はありません（コードの丸写しやレビュー破綻を防ぐため）。

* **触った機能から育てる:** 導入時は `docs/feature/` は空で構いません。改修やバグ修正が入った機能から順次仕様書を作成します。
* **推測で書かない:** 既存コードの初回ドキュメント化では、人間と合意できた範囲だけを記載し、未調査の周辺ロジックは `※未確認（既存コード参照）` と明記します。
* **コードの丸写し禁止:** 型定義や内部関数名などコードを見れば分かる詳細は書かず、ビジネスルール・制約・状態遷移・設計判断（Why）のみを残します。

---

## ディレクトリ構成

```text
<導入先リポジトリルート>/
├── AGENTS.md                          # 全タスク共通の必須制約・ワークフロー定義（自動読込）
├── .gitignore                         # ddd/planning/ を除外対象に追加
├── docs/                              # 【Git管理】プロダクトの最新の真実（3カテゴリ固定）
│   ├── README.md                      # ルートIndex（3カテゴリへのリンクのみ・変更頻度ゼロ）
│   ├── design/
│   │   ├── README.md                  # 基本設計思想・共通ガイドのIndex
│   │   └── decisions/                 # 【追記専用】重要な技術選定・却下案（ADR）
│   ├── feature/
│   │   └── README.md                  # 機能仕様書のIndex
│   └── devops/
│       └── README.md                  # 監視・運用・デプロイ手順のIndex
├── ddd/
│   └── planning/                      # 【.gitignore対象】タスクごとの作業用スペース
│       └── YYYYMMDD-<task-name>/
│           ├── plan.md                # 実装計画・スコープ・副作用チェック
│           ├── log.md                 # 進捗・試行錯誤・再開用Next Action
│           └── pr-draft.md            # PR本文の下書き（$ddd-finishで生成）
└── .agents/
    └── skills/                        # Codex CLI 用スキル定義（フラット構成）
        ├── ddd-plan/                  # Phase 1: 調査・計画・承認ゲート
        ├── ddd-work/                  # Phase 2: 実装・中断・再開
        └── ddd-finish/                # Phase 3: docs蒸留・構造検証・PR下書き生成