# Examples

Ready-to-run test plans for the `qainsights/jmeter` image.

## `http-csv.jmx`

This plan sends HTTP GET requests, reading the request paths and sampler labels from `users.csv`. It checks that every response is HTTP 200 and writes an HTML report.

Linux and macOS:

```bash
cd examples
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/jmeter" qainsights/jmeter \
  -n -t http-csv.jmx -l results.jtl -e -o report
```

Windows PowerShell:

```powershell
cd examples
docker run --rm -v "${PWD}:/jmeter" qainsights/jmeter -n -t http-csv.jmx -l results.jtl -e -o report
```

Open `report/index.html` when the run finishes. Delete `results.jtl` and `report/` before running again, because JMeter will not overwrite a non-empty report folder.

### Settings

Pass any of these with `-J<name>=<value>`:

| Property | Default | Meaning |
|----------|---------|---------|
| `host` | `jsonplaceholder.typicode.com` | Target host (HTTPS) |
| `threads` | `2` | Concurrent virtual users |
| `rampup` | `2` | Seconds to start all users |
| `loops` | `4` | Iterations per user |

Example: `-n -t http-csv.jmx -Jthreads=10 -Jloops=20 -l results.jtl`

### Using your own data

Edit `users.csv`. The first line contains the variable names (`path,label`), and each row after it is one request. Rows repeat in order across all users. If a value contains a comma, wrap it in double quotes.
