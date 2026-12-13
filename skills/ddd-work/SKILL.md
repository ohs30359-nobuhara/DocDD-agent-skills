---
name: ddd-work
description: 承認済みの plan.md に基づいて実装を進め、log.md を更新しながら中断・再開を正確に管理する。
---

# DDD Work / Resume Skill

## 前提条件
- 対象の `plan.md` の `Status` が `Ready` または `In Progress` であること。`Draft` の場合は実装を開始せず、`$ddd-plan` で計画を完了させるよう案内する。
- 着手時、`Status` が `Ready` であれば `In Progress` に更新する。

## 再開プロトコル (Resume Protocol)
セッション開始時および作業再開時は、コードを1行も書く前に必ず以下の4ステップを実行する。
1. 対象の `plan.md` を読み、最終ゴール・スコープ外（やってはいけないこと）・制約を確認する。
2. `log.md` の `Current State` と `Dead Ends & Discoveries` を読む。
3. **`git status` と `git diff` を実行し、`log.md` の記述と実際のコード状態にズレがないか突合する。** ズレがある場合は実際のコードを正とし、`log.md` を補正する。
4. ユーザーに対し「現在の進捗」と「これから実行する Next Action」を2〜3行で宣言してから実装を開始する。

## 実装中の更新ルール

### `log.md` の更新トリガー
以下のタイミングで必ず `log.md` を更新する。
- **サブタスク完了時:** `plan.md` のチェックボックスを `[x]` にし、`log.md` の `Execution Log` に1行サマリを追記、`Current State` を次のタスクへ上書きする。
- **方針転換・ボツ案発生時:** `Dead Ends & Discoveries` に「何を試してなぜダメだったか」を簡潔に追記する。
- **中断・終了時:** `Current State` の `Next Action` を「次のセッションのAIが迷わず1手目を打てる粒度（ファイルパス・関数名・コマンド）」で上書きする。

### `log.md` の記述制約
- 長文のスタックトレースやコード全文を貼ってはならない（原因の要約とファイル名・行番号のみ）。

### `plan.md` との同期ルール
- 実装中に「設計方針」「スコープ」「副作用」が変わる軌道修正が発生した場合、`log.md` だけにメモしてはならない。必ず `plan.md` を更新し、必要であればユーザーに確認を取る。

## 完了判定
- `plan.md` の全タスクリストと「正常系の完了条件」、および副作用テーブルの「検証方法」をすべて実行・確認する。
- すべてパスしたら `plan.md` の `Status` を `Done` に更新し、`$ddd-finish` への移行を提案する。
```

Agents
```
# Project Rules & DDD Workflow

## Development Workflow (DDD)
すべての機能開発・仕様変更・リファクタリングは以下の3フェーズで進めること。

1. **Plan (`$ddd-plan`):** 実装前に必ず計画を立て、`plan.md` が `Status: Ready` になるまでソースコードを一切編集してはならない。
2. **Work (`$ddd-work`):** 承認済みの `plan.md` に基づいて実装し、`log.md` を更新しながら進める。中断後の再開もこのスキルを使う。
3. **Finish (`$ddd-finish`):** 実装完了後、`docs/` へ仕様を蒸留・反映し、構造検証をパスした上でPRを作成する。

## Documentation Rules (`docs/`)
- `docs/` 配下は `design/`（基本設計思想）、`feature/`（機能仕様）、`devops/`（監視・運用）の3カテゴリのみとする。
- ドキュメントを読む際は、必ず `docs/README.md` → 該当カテゴリの `README.md` → 対象ファイルの2ホップで探索すること。
- ドキュメントとソースコードに矛盾がある場合、現状の動作はソースコードを正としつつ、ドキュメントの陳腐化を `plan.md` に記録すること。

## 必須実装制約 (Mandatory Constraints)
※横断的でLinterでは防げないルールのみ1行＋詳細リンクで記載する（肥大化防止のため10〜15項目以内を目安とする）。

- 外部API呼び出しは `net/http` を直接使わず `infra.NewHTTPClient` を経由すること（詳細: `docs/design/api-client.md`）。
- 実装設計では pkg designの思想に違反しないこと. (詳細: `docs/design/package.md`)