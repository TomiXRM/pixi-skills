# macOS: self-built C++ ノードの `_PyExc_RuntimeError` クラッシュ

osx-arm64 + RoboStack の最大の落とし穴。SPEC が言う「ROS 2 を各 OS で使う懸念」の
具体例。実機で原因特定と修正の検証まで完了した。

## 症状

`colcon build` した自前 C++ ノードを `ros2 run <pkg> <node>` で起動すると即異常終了:

```text
dyld[...]: symbol not found in flat namespace '_PyExc_RuntimeError'
[ros2run]: Abort trap: 6
```

直接バイナリ実行でも同じ（`ros2 run` 固有ではない）。Python ノードは問題なし。
RoboStack 同梱の prebuilt C++ ノード（`demo_nodes_cpp talker`）は動く。

## 原因

各メッセージ package の `lib<pkg>__rosidl_generator_py.dylib`（Python バインディング
生成物）が `_PyExc_RuntimeError` 等の libpython シンボルを **flat namespace の未定義
参照** として持つ。自前 C++ ノードは typesupport を辿る過程でこの dylib を load し、
libpython が居ない純 C++ プロセスではシンボル解決に失敗して abort する。
`nm -u .../lib*__rosidl_generator_py.dylib | grep _PyExc_RuntimeError` で確認した。

## 効かない対策

- **activation で `DYLD_INSERT_LIBRARIES` を export**: macOS の SIP が、制限付き
  バイナリ（`/bin/bash` 等）起動時に `DYLD_*` を環境から剥奪する。スクリプトは
  実行され export も走るのに、`pixi run` 配下の子プロセスには伝わらない。
- **`ros2 run` 直前にインラインで `DYLD_INSERT_LIBRARIES`**: `ros2 run` は python
  プロセスなので、既に load 済みの libpython を二重 insert して **segfault** する。
- **`find_package(Python3)` を素で呼ぶ**: Homebrew の python（環境外）に
  リンクし、環境の自己完結性を壊す。`@rpath` でなく絶対パスになる。

## 効く対策（採用）

C++ package の `CMakeLists.txt` で、**環境の** libpython を `@rpath` リンクする。

```cmake
if(APPLE)
  set(Python3_FIND_STRATEGY LOCATION)
  if(DEFINED ENV{CONDA_PREFIX})
    set(Python3_ROOT_DIR "$ENV{CONDA_PREFIX}")
    set(Python3_EXECUTABLE "$ENV{CONDA_PREFIX}/bin/python")
  endif()
  find_package(Python3 COMPONENTS Development REQUIRED)
  target_link_libraries(<target> Python3::Python)
endif()
```

検証結果: `otool -L` が `@rpath/libpython3.11.dylib`（環境内）を指し、`env -i` の
clean shell から環境変数トリックなしで `ros2 run cpp_demo talker` が動作した。
`@rpath` 経由なので環境ごと移動しても解決でき、再現性を壊さない。

## 付随知見

- `setsid` は macOS に無い。孤児プロセス対策は `pkill -f <pattern>` 等を使う。
- `timeout` コマンドも macOS 標準には無い（`gtimeout` か `sleep`+`pkill`）。
- `ros2 run` の PID（python wrapper）だけ kill しても実ノードが孤児化する。
