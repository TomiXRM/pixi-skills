# Env var priority and built-in variables

From the pixi docs
(<https://pixi.prefix.dev/latest/reference/environment_variables/>), confirmed on
this machine.

## Priority (higher overrides lower)

```text
1. task.env                         (a task's own [tasks.x] env = {...})
2. [activation.env]                 (workspace/feature activation env table)
3. activation scripts               ([activation] scripts = [...])
4. dependencies' activation scripts (installed packages' own activation)
5. variables from the outside shell
```

"Variables defined at a higher priority will override those defined at a lower
priority." So your outer-shell value loses to `[activation.env]`, which loses to
a task's `env`.

## Built-in variables pixi sets (cannot be overridden externally)

- `CONDA_PREFIX` — path to the active environment
- `CONDA_DEFAULT_ENV` — environment name
- `PIXI_PROJECT_ROOT` — project root directory
- `PIXI_PROJECT_NAME` — project name
- `PIXI_PROJECT_MANIFEST` — path to `pixi.toml`
- `PIXI_PROJECT_VERSION` — project version
- `PIXI_ENVIRONMENT_NAME` — environment name (default: `default`)
- `PIXI_ENVIRONMENT_PLATFORMS` — comma-separated supported platforms
- `PIXI_PROMPT` — shell prompt text
- `INIT_CWD` — directory where the command was launched (only in `pixi run`)
- `PATH` — prepended with the environment's `bin`

These are set by `pixi run` / `pixi shell` / `pixi shell-hook` and are not
overridable by exporting them in your shell.

## Variables that configure pixi itself

Set these in your shell (not in the manifest) to change pixi's behaviour:

- `PIXI_HOME` — pixi home dir (global installs, etc.)
- `PIXI_CACHE_DIR` — package/cache directory (rattler cache)
- `PIXI_NO_CONFIG` — ignore config files
- `PIXI_CONFIG_FILE` — explicit config file
- `PIXI_OVERRIDE_PLATFORM` — solve/run as another platform
- `RATTLER_AUTH_FILE` — auth credentials file for private channels
