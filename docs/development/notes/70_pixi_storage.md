# pixi のストレージ逼迫

`pixi-storage` skill の根拠。実機で診断・解消した経験。

## どこが容量を食うか

- **rattler パッケージキャッシュ**（`pixi info` の "Cache dir"、macOS は
  `~/Library/Caches/rattler`）— 共有ダウンロード置き場。しばしば最大。
- **プロジェクトの env**（`<project>/.pixi/envs/<name>`）— 解決済み環境。
- **global tool env**（`~/.pixi/envs/<tool>`）— 通常は小さい。

## 最重要の落とし穴: hardlink vs copy（別ボリューム）

env はキャッシュと **同一ファイルシステム/ボリューム上にあるとき**だけハードリンクで
共有する。別ボリューム（`/tmp`、外付け、別 APFS ボリューム等）にあると **フルコピー**
になり、N 個の env が N 倍の容量を食う。pixi のディスク暴走の最頻原因。

実例: このセッションの scratchpad は `/private/tmp`（rattler キャッシュとは別ボリューム）
にあり、FB ループで作った多数の ros-desktop env が各 ~3.5GB のフルコピーになって
合計 ~53GB を占有していた。

## 診断

- ツール: `pixi global install dua-cli diskonaut`。`dua` が PATH に無ければ
  `~/.pixi/bin/dua`。
- 非対話: `dua <cache> <~/.pixi> <project>/.pixi`、`dua <dir>/*`、
  `find ~ -type d -path "*/.pixi/envs/*"`。
- 対話 TUI（ユーザーが手元の端末で）: `dua i <path>`, `diskonaut <path>`。
  自動化シェルでは TTY が無く描画できないので実行しない。

## 整理（特定→ユーザー確認→実行。勝手に消さない）

- `pixi clean cache`（キャッシュ削除、次回 install で再 DL・可逆）。
- `pixi clean` or `rm -rf <project>/.pixi`（env 削除、`pixi install` で再生成・可逆）。
- 使い捨て workspace はディレクトリごと削除。
- 根本対策: プロジェクトをキャッシュと同ボリュームに置く、または `PIXI_CACHE_DIR`
  を env と同ボリュームに設定（ハードリンク復活）。
- **env を 1 つに集約（任意・提示して尋ねる、強制しない）**: `pixi workspace
  register -n <name>` で workspace をグローバル登録し、任意ディレクトリから
  `pixi run -w <name> ...` / `pixi shell -w <name>` で参照（`-w` は run/shell/add/
  install/list が対応）。巨大 env（ROS2 等）の per-project 複製を防ぐ。pixi 0.71.2
  で実機確認済み。ユーザーのワークフローを変えるので、勝手に再構成せず選択肢として
  提案し意思確認すること。
- 注: macOS APFS では同一ボリュームの env はキャッシュと clonefile(COW) でブロック
  共有することがあり、`dua` の単純合算は上限値として見る。
