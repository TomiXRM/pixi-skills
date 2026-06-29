# RMW, QoS, discovery, and comms

Recipes for ROS 2 communication under pixi + RoboStack, with the macOS-specific
gotchas called out. All examples assume an isolated `ROS_DOMAIN_ID` so they do
not cross-talk with other ROS 2 workloads on the machine.

## macOS: use CycloneDDS (the default Fast DDS does not work)

On macOS (verified on osx-arm64) the default Fast DDS RMW fails for inter-process
comms: a publisher runs but a separate subscriber receives nothing, and
`ros2 topic pub` / `rclpy.init` can hang for minutes. The firewall being off does
not help. Switch the whole workspace to **CycloneDDS**:

```bash
pixi add ros-jazzy-rmw-cyclonedds-cpp
```

```toml
# pixi.toml — applies to every pixi run (RMW_IMPLEMENTATION is a normal env var,
# so unlike DYLD_* it survives macOS SIP)
[activation.env]
RMW_IMPLEMENTATION = "rmw_cyclonedds_cpp"
```

Verified: with CycloneDDS a separate subscriber receives the publisher's
messages; the same `ROS_DOMAIN_ID` communicates while different IDs stay
isolated. The first CycloneDDS launch is slow (macOS Gatekeeper verifies the
unsigned dylib); later runs are fast. Always confirm comms with a
publisher→subscriber round trip before blaming your nodes.

## RMW selection and the daemon

```bash
RMW_IMPLEMENTATION=rmw_cyclonedds_cpp pixi run ros2 run demo_nodes_cpp talker
```

After switching `RMW_IMPLEMENTATION` you **must** reset the daemon, or the CLI
keeps talking to a daemon started on the old RMW and reports false failures:

```bash
pixi run ros2 daemon stop
```

The three RMWs are all installable on this Mac:

```bash
pixi add ros-jazzy-rmw-fastrtps-cpp ros-jazzy-rmw-cyclonedds-cpp ros-jazzy-rmw-zenoh-cpp
```

## Zenoh

`rmw_zenoh` needs its router running first; without it nodes stay silent (that
is "router not started", not "comms broken"):

```bash
pixi run ros2 run rmw_zenoh_cpp rmw_zenohd          # terminal 1 (router)
RMW_IMPLEMENTATION=rmw_zenoh_cpp pixi run ros2 run demo_nodes_cpp talker    # 2
RMW_IMPLEMENTATION=rmw_zenoh_cpp pixi run ros2 run demo_nodes_cpp listener  # 3
```

Stop the daemon (`ros2 daemon stop`) before switching to/from Zenoh.

## ROS_DOMAIN_ID

Nodes only see each other on the same domain. Use this both to isolate your work
and to explain "why can't they see each other":

```bash
ROS_DOMAIN_ID=42 pixi run ros2 run demo_nodes_cpp talker     # same id -> talk
ROS_DOMAIN_ID=42 pixi run ros2 run demo_nodes_cpp listener
ROS_DOMAIN_ID=43 pixi run ros2 run demo_nodes_cpp listener   # different -> silent
```

## QoS

Incompatible QoS silently prevents matching — diagnose it as QoS, not RMW:

- A `reliable` subscriber will not match a `best_effort` publisher.
- A late-joining subscriber only gets the last sample if the publisher is
  `transient_local` (latched):

```bash
pixi run ros2 topic pub --qos-durability transient_local /latched \
  std_msgs/msg/String "{data: hello}"
pixi run ros2 topic echo --qos-durability transient_local /latched
```

## Orphan-free multi-process orchestration (macOS notes)

- `setsid` and `timeout` are not present by default on macOS. Use background +
  `sleep` + `pkill -f <pattern>` instead.
- Killing the `ros2 run` PID alone leaves the node orphaned (the Python wrapper
  forks the node). Kill by pattern (`pkill -9 -f demo_nodes_cpp`) or run the
  node in the foreground and signal the whole process group.
