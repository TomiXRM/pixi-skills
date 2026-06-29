# C++ package (`ament_cmake`)

A minimal, verified `ament_cmake` package that builds and runs under pixi +
RoboStack on macOS and Linux. The macOS-only block is the important part — omit
it and self-built C++ nodes crash at launch on macOS.

## Layout

```text
src/cpp_demo/
├── package.xml
├── CMakeLists.txt
└── src/talker.cpp
```

## package.xml

```xml
<?xml version="1.0"?>
<package format="3">
  <name>cpp_demo</name>
  <version>0.0.1</version>
  <description>C++ ament_cmake demo</description>
  <maintainer email="dev@example.com">dev</maintainer>
  <license>Apache-2.0</license>
  <buildtool_depend>ament_cmake</buildtool_depend>
  <depend>rclcpp</depend>
  <depend>std_msgs</depend>
  <export>
    <build_type>ament_cmake</build_type>
  </export>
</package>
```

Every `<depend>` here must also exist as a `ros-jazzy-<pkg>` entry in
`pixi.toml` (dual-manage). `rclcpp`/`std_msgs` come in with `ros-jazzy-desktop`;
extra messages need their own `pixi add ros-jazzy-<pkg>`.

## CMakeLists.txt

```cmake
cmake_minimum_required(VERSION 3.10)
project(cpp_demo)

find_package(ament_cmake REQUIRED)
find_package(rclcpp REQUIRED)
find_package(std_msgs REQUIRED)

add_executable(talker src/talker.cpp)
ament_target_dependencies(talker rclcpp std_msgs)

# macOS (RoboStack) ONLY — required, not optional:
# A self-built C++ node transitively loads the *__rosidl_generator_py dylibs,
# which reference libpython symbols (e.g. _PyExc_RuntimeError) via a flat
# namespace. In a pure C++ process those are unresolved and the node aborts at
# launch ("symbol not found in flat namespace"). Link THIS environment's
# libpython to resolve them. Pin discovery to the active conda/pixi env so a
# system/Homebrew Python is never linked.
if(APPLE)
  set(Python3_FIND_STRATEGY LOCATION)
  if(DEFINED ENV{CONDA_PREFIX})
    set(Python3_ROOT_DIR "$ENV{CONDA_PREFIX}")
    set(Python3_EXECUTABLE "$ENV{CONDA_PREFIX}/bin/python")
  endif()
  find_package(Python3 COMPONENTS Development REQUIRED)
  target_link_libraries(talker Python3::Python)
endif()

install(TARGETS talker DESTINATION lib/${PROJECT_NAME})

ament_package()
```

Verify the fix with `otool -L install/cpp_demo/lib/cpp_demo/talker | grep -i
python` — it must show `@rpath/libpython3.NN.dylib` (the env's Python), not a
`/opt/homebrew/...` path.

## src/talker.cpp

```cpp
#include <chrono>
#include "rclcpp/rclcpp.hpp"
#include "std_msgs/msg/string.hpp"

using namespace std::chrono_literals;

class Talker : public rclcpp::Node {
public:
  Talker() : Node("cpp_talker"), count_(0) {
    pub_ = create_publisher<std_msgs::msg::String>("cpp_chatter", 10);
    timer_ = create_wall_timer(500ms, [this]() {
      std_msgs::msg::String msg;
      msg.data = "cpp hello " + std::to_string(count_++);
      RCLCPP_INFO(get_logger(), "%s", msg.data.c_str());
      pub_->publish(msg);
    });
  }
private:
  rclcpp::Publisher<std_msgs::msg::String>::SharedPtr pub_;
  rclcpp::TimerBase::SharedPtr timer_;
  size_t count_;
};

int main(int argc, char **argv) {
  rclcpp::init(argc, argv);
  rclcpp::spin(std::make_shared<Talker>());
  rclcpp::shutdown();
  return 0;
}
```

## Build and run

```bash
pixi run build                         # colcon build --symlink-install
# first build creates install/setup.sh; wire activation (see SKILL.md), then:
pixi run ros2 run cpp_demo talker
```
