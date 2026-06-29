# Custom interfaces (msg / srv / action)

A dedicated `ament_cmake` interface package generates the message/service/action
types; C++ and Python nodes then depend on it. The generators ship with
`ros-jazzy-desktop`, so no extra `pixi add` is needed for the basics.

## Layout

```text
src/my_msgs/
├── package.xml
├── CMakeLists.txt
├── msg/SensorStatus.msg
├── srv/ResetCounter.srv
└── action/MoveAxis.action
```

## Interface files

```text
# msg/SensorStatus.msg
uint8 level
string message
```

```text
# srv/ResetCounter.srv
int64 start
---
bool ok
```

```text
# action/MoveAxis.action
float64 target
---
float64 final
---
float64 progress
```

## package.xml

```xml
<?xml version="1.0"?>
<package format="3">
  <name>my_msgs</name>
  <version>0.0.1</version>
  <description>Custom interfaces</description>
  <maintainer email="dev@example.com">dev</maintainer>
  <license>Apache-2.0</license>
  <buildtool_depend>ament_cmake</buildtool_depend>
  <buildtool_depend>rosidl_default_generators</buildtool_depend>
  <exec_depend>rosidl_default_runtime</exec_depend>
  <member_of_group>rosidl_interface_packages</member_of_group>
  <export>
    <build_type>ament_cmake</build_type>
  </export>
</package>
```

## CMakeLists.txt

```cmake
cmake_minimum_required(VERSION 3.10)
project(my_msgs)

find_package(ament_cmake REQUIRED)
find_package(rosidl_default_generators REQUIRED)

rosidl_generate_interfaces(${PROJECT_NAME}
  "msg/SensorStatus.msg"
  "srv/ResetCounter.srv"
  "action/MoveAxis.action"
)

ament_package()
```

## Build and verify

```bash
pixi run build
pixi run ros2 interface show my_msgs/msg/SensorStatus
pixi run ros2 interface show my_msgs/srv/ResetCounter
pixi run ros2 interface show my_msgs/action/MoveAxis
```

## Using the interfaces

- In a consumer package's `package.xml`: `<depend>my_msgs</depend>`.
- C++ (`ament_cmake`): `find_package(my_msgs REQUIRED)` +
  `ament_target_dependencies(<target> rclcpp my_msgs)`. On macOS the consumer
  C++ node still needs the libpython link block from
  [cpp-package.md](cpp-package.md).
- Python: `from my_msgs.msg import SensorStatus`.

If a message type from another package is referenced (e.g. `geometry_msgs`),
add `find_package(geometry_msgs REQUIRED)`,
`rosidl_generate_interfaces(... DEPENDENCIES geometry_msgs)`, the `<depend>` in
`package.xml`, and `pixi add ros-jazzy-geometry-msgs` (dual-manage).
