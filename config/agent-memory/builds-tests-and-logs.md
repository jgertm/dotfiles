# Builds, tests, and logs

Check the actual exit status of builds and tests. If you pipe output through `tee` or a filter, enable `pipefail`.

Capture long-running output at one fixed log path per task, such as `<scratchpad>/build.log`, and overwrite that same file on every run and retry. Never switch to a new timestamped or numbered filename, because the user follows these logs with `tail -F` and a new name breaks that.
