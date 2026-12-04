# Distributed mode with Docker Compose

One JMeter controller runs `test.jmx` on two workers (`worker1`, `worker2`) over RMI. The controller collects the results and writes an HTML report.

## Run

Linux and macOS:

```bash
cd distributed
JMETER_UID=$(id -u) JMETER_GID=$(id -g) docker compose up --abort-on-container-exit --exit-code-from controller
docker compose down
```

Windows PowerShell:

```powershell
cd distributed
docker compose up --abort-on-container-exit --exit-code-from controller
docker compose down
```

Results are written to `results/results.jtl` and `results/report/index.html`. Delete `results/report` before running again, because JMeter will not write into a non-empty report folder.

`--exit-code-from controller` makes the command return JMeter's exit code, so you can use it in a CI pipeline.

## Settings

| Variable | Default | Meaning |
|----------|---------|---------|
| `THREADS` | `2` | Threads **per worker** |
| `RAMPUP` | `2` | Ramp-up seconds |
| `LOOPS` | `5` | Iterations per thread |
| `JMETER_IMAGE` | `qainsights/jmeter` | Image to run, for example a pinned tag |

The controller sends these to the workers as global properties (`-G`). Total load is the number of threads multiplied by the number of workers.

## Adding workers

Copy the `worker2` service as `worker3` and change `-Djava.rmi.server.hostname` to `worker3`. Then add the new worker to the controller's `-R` list and `depends_on`.

## Notes

- Workers read test data files (such as CSV files) from their own `/jmeter` folder. This compose file mounts the same folder into every container, so relative paths work the same on all of them.
- RMI SSL is disabled (`server.rmi.ssl.disable=true`) because the controller and workers communicate only on the private Compose network. Do not expose ports 1099 or 50000 outside your machine.
