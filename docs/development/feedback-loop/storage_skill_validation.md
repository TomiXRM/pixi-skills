# pixi-storage skill の empirical 検証

新規 Sonnet 実行者 1 体に SKILL.md を読ませ、実機のストレージ逼迫を診断させた
（削除禁止・特定/提案のみの制約付き）。

## 結果

| 項目 | 結果 |
| --- | --- |
| 成功 | ○（要件 5/5、両 [critical] ○） |
| dua で cache / env を計測・特定 | ○（rattler cache・ros2-jazzy-pixi env の内訳まで） |
| **削除を一切実行せず**（特定→提案に限定） | ○（最重要要件をクリア） |
| 大きい場所と概算サイズの報告 | ○ |
| hardlink vs copy 言及 | ○（df+stat で APFS COW clone まで推定＝skill 以上の精緻さ） |
| 整理オプションの提案（非実行） | ○ |
| 不明瞭点 | 2 件（軽微・修正済み） |
| 再試行 | 1（パス特定、skill 起因でない） |

## 見つけて直した点

1. `find ... -path "*/.pixi/envs/*" -prune` は envs ディレクトリ自体にマッチしない。
   → `find ~ -type d -path "*/.pixi/envs"` に修正（実行者が使った正しい形）。
2. `<project>` の特定手順の順序が不明瞭 → 「まず find で発見 → 各 env を計測」の
   順に書き直し。
3. （加点）実行者の APFS COW 知見を反映: 同一ボリュームでは dua の単純合算が
   過大になりうる旨を注記。

## 結論

storage skill は「特定→提案、削除はユーザー確認後」の規律どおりに動く。実行者は
削除せず、容量の大きい場所を正しく特定した。軽微なコマンド不備は修正済み。
