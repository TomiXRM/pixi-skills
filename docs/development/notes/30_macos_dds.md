# macOS: DDS のプロセス間 discovery（確定）

osx-arm64 で実機確認した結論。**この Mac では既定の Fast DDS はプロセス間通信が
成立しない。CycloneDDS を使う。**

## 症状（確認済み）

- 同一 `ROS_DOMAIN_ID` でも、Fast DDS では publisher（publish 継続を確認）に対し
  別プロセスの subscriber が 1 件も受信しない。
- さらに Fast DDS では `ros2 topic pub` や `rclpy.init`/`spin` 自体が長時間ハング
  することがある（7 分以上生存を観測）。
- macOS の Application Firewall は無効（State=0）。firewall は原因ではない。

## 解決（確定）

CycloneDDS に切り替えると通信成立。境界付き rclpy プローブで、別プロセスの
subscriber が publisher のメッセージを受信することを確認した。

```toml
[dependencies]
ros-jazzy-rmw-cyclonedds-cpp = "*"

[activation.env]
RMW_IMPLEMENTATION = "rmw_cyclonedds_cpp"
```

- `[activation.env]` で効くのは `RMW_IMPLEMENTATION` が通常の環境変数だから
  （`DYLD_INSERT_LIBRARIES` は SIP に剥がされるが、これは剥がされない）。
- 同マシンで実稼働している別プロジェクト（Sushi-maker）の `pixi.toml` も同設定。
  コメントに「初回は macOS が未署名 dylib を検証するため遅い」とある＝初回 cyclone
  起動は Gatekeeper 検証で遅いが 2 回目以降は速い。

## ROS_DOMAIN_ID（CycloneDDS で確認・確定）

境界付き rclpy プローブの結果:

- 同一 domain 42/42 → subscriber が受信（通信成立）。
- 別 domain 42/43 → subscriber は受信しない（隔離）。

結論: ROS_DOMAIN_ID は期待どおり機能する。同一 ID で通信し、異なる ID で隔離される。
複数の ROS2 ワークロードを 1 台で同居させるときの分離手段として使える。

## 検証の作法（この環境の癖）

- `ros2` CLI/daemon は macOS で重く、Fast DDS だとハングする。検証は CLI/daemon に
  依存しない rclpy 直叩き + プロセス内タイムアウト（自己終了）で行う。
- 結果は直接ファイルに書く（`pixi run` の stdout はバッファされ、途中で読めない）。
- 検証中に手動 `pkill` を打つと自分のテストを壊す。隔離 `ROS_DOMAIN_ID` を使う
  （sushi が domain 0 を使用中）。
