# CI templates

Copy-paste pipelines that run a JMeter test plan with `qainsights/jmeter:5.6.3`, fail the job when any sample fails or none run, and keep the JTL, HTML report and log as artifacts.

| CI system | Template | Copy to |
| --- | --- | --- |
| GitHub Actions | [`github-actions.yml`](github-actions.yml) | `.github/workflows/load-test.yml` |
| GitLab CI | [`gitlab-ci.yml`](gitlab-ci.yml) | `.gitlab-ci.yml` |
| Azure DevOps | [`azure-pipelines.yml`](azure-pipelines.yml) | `azure-pipelines.yml` |
| Jenkins | [`Jenkinsfile`](Jenkinsfile) | `Jenkinsfile` (needs the Docker Pipeline plugin) |

All templates expect the plan at `tests/test.jmx`; change the `-t` path to match your repository. The Azure template writes everything to `out/` and publishes it as a single `jmeter-results` artifact.

## How failures are detected

The container exits with JMeter's exit code, which catches a missing plan or a startup error. JMeter still exits 0 when samples fail or never run, so each template adds this check:

```sh
awk -F':' '/^ *"Total" *:/ { total = 1 } total && /"sampleCount"/ { samples = $2 + 0 } total && /"errorCount"/ { errors = $2 + 0; exit } END { print samples + 0, "samples,", errors + 0, "errors"; exit (samples == 0 || errors > 0) }' report/statistics.json
```

It reads the `Total` totals from `report/statistics.json`, which the HTML report (`-e -o report`) writes. The job fails when any sample has an error, when no samples ran (for example, every thread stopped on a missing CSV file), or when the report was not generated.

## GitLab and Jenkins

These run inside the image, so they clear the entrypoint (`entrypoint: [""]`, `args '--entrypoint='`) and call `jmeter` directly. It is on `PATH`.
