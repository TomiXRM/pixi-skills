# Python package (`ament_python`)

A minimal, verified `ament_python` package. Unlike C++, Python nodes need **no**
macOS-specific fix — they run inside the Python interpreter, so the libpython
symbols are already present.

## Layout

```text
src/py_demo/
├── package.xml
├── setup.py
├── setup.cfg
├── resource/py_demo          # empty marker file
└── py_demo/
    ├── __init__.py
    └── talker.py
```

## package.xml

```xml
<?xml version="1.0"?>
<package format="3">
  <name>py_demo</name>
  <version>0.0.1</version>
  <description>Python ament_python demo</description>
  <maintainer email="dev@example.com">dev</maintainer>
  <license>Apache-2.0</license>
  <depend>rclpy</depend>
  <depend>std_msgs</depend>
  <export>
    <build_type>ament_python</build_type>
  </export>
</package>
```

## setup.py

```python
from setuptools import find_packages, setup

package_name = "py_demo"

setup(
    name=package_name,
    version="0.0.1",
    packages=find_packages(exclude=["test"]),
    data_files=[
        ("share/ament_index/resource_index/packages", ["resource/" + package_name]),
        ("share/" + package_name, ["package.xml"]),
    ],
    install_requires=["setuptools"],
    zip_safe=True,
    maintainer="dev",
    maintainer_email="dev@example.com",
    description="Python ament_python demo",
    license="Apache-2.0",
    entry_points={
        "console_scripts": [
            "py_talker = py_demo.talker:main",
        ],
    },
)
```

The `setuptools<=58.2.0` pin in `pixi.toml` matters here: a newer setuptools
makes `ament_python` builds fail or emit deprecation errors.

## setup.cfg

```ini
[develop]
script_dir=$base/lib/py_demo
[install]
install_scripts=$base/lib/py_demo
```

## py_demo/talker.py

```python
import rclpy
from rclpy.node import Node
from std_msgs.msg import String


class Talker(Node):
    def __init__(self):
        super().__init__("py_talker")
        self.pub = self.create_publisher(String, "py_chatter", 10)
        self.count = 0
        self.create_timer(0.5, self.tick)

    def tick(self):
        msg = String()
        msg.data = f"py hello {self.count}"
        self.count += 1
        self.get_logger().info(msg.data)
        self.pub.publish(msg)


def main():
    rclpy.init()
    node = Talker()
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == "__main__":
    main()
```

`resource/py_demo` and `py_demo/__init__.py` are empty files. Build and run:

```bash
pixi run build
pixi run ros2 run py_demo py_talker
```

## PyPI / conda dependencies

- conda-forge lib (preferred when available): `pixi add numpy colorama`.
- PyPI-only lib: `pixi add --pypi sqlmodel`. Never `pip install`.
- Import-test inside the env: `pixi run python -c "import sqlmodel"`.
