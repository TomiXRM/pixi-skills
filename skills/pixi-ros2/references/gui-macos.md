# GUI on macOS and headless

RoboStack ships native Qt builds, so `turtlesim` and `rviz2` open real macOS
windows with no XQuartz/X server. The split below keeps the same skill working
on a developer's Mac and in headless CI.

## Local GUI (macOS)

```bash
pixi run ros2 run turtlesim turtlesim_node      # opens a window
pixi run rviz2                                   # opens a window
```

Verified on osx-arm64: `turtlesim_node` starts, spawns `turtle1`, and appears as
a real foreground GUI process; with CycloneDDS a `cmd_vel` publisher drives it. A
full-screen terminal can occlude the window in a `screencapture -x` of the whole
display — capture the specific window (see below) or bring it to the front first.
Note: killing the `ros2 run` PID leaves `turtlesim_node` orphaned (kill the node
PID too).

Drive turtlesim from a second process:

```bash
pixi run ros2 run turtlesim turtle_teleop_key    # arrow keys
# or scripted motion:
pixi run ros2 topic pub -r 2 /turtle1/cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 1.0}, angular: {z: 0.8}}"
```

## Verifying the window without a human (this machine)

`screencapture` and `cliclick` are available, so a window can be verified
programmatically:

```bash
# capture the whole screen to a PNG (then inspect the image)
screencapture -x /tmp/turtlesim.png

# click at absolute screen coords (e.g. focus the window) / move the mouse
cliclick c:1200,700
```

Capture a few frames before/after sending `cmd_vel` to show the turtle moved.
`screencapture -x` suppresses the capture sound; output is a normal PNG that can
be read back and visually checked.

## Headless / CI

Do not launch the GUI blindly where there is no display:

- Smoke-test without a window: `pixi run rviz2 --help`, `pixi run ros2 run
  turtlesim turtlesim_node --ros-args -p ...` may still need a display — prefer
  `--help` for a pure import/availability check.
- On Linux CI use `xvfb-run pixi run rviz2`.
- Always record WHY a GUI step was skipped (no display) rather than silently
  passing.

## macOS notes

- Inter-process comms must be working first (see
  [rmw-qos-comms.md](rmw-qos-comms.md)) or `turtle_teleop_key` cannot drive
  `turtlesim_node`.
- The first window launch may prompt for screen-recording / accessibility
  permission for the controlling terminal; grant it once for screenshots and
  `cliclick` to work.
