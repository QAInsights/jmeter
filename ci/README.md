# CI templates

Copy-paste pipelines that run a JMeter test plan with `qainsights/jmeter:5.6.3`, fail the job when any sample fails, and keep the JTL, HTML report and log as artifacts.

| CI system | Template | Copy to |
| --- | --- | --- |
| GitHub Actions | [`github-actions.yml`](github-actions.yml) | `.github/workflows/load-test.yml` |
| GitLab CI | [`gitlab-ci.yml`](gitlab-ci.yml) | `.gitlab-ci.yml` |
| Azure DevOps | [`azure-pipelines.yml`](azure-pipelines.yml) | `azure-pipelines.yml` |
| Jenkins | [`Jenkinsfile`](Jenkinsfile) | `Jenkinsfile` (needs the Docker Pipeline plugin) |

All templates expect the plan at `tests/test.jmx`; change the `-t` path to match your repository.

## How failures are detected

The container exits with JMeter's exit code, which catches a missing plan or a startup error. JMeter still exits 0 when samples fail, so each template adds this check:

```sh
awk -F, 'NR > 1 && $8 == "false" { failed++ } END { print failed + 0, "failed samples"; exit failed > 0 }' results.jtl
```

It reads the `success` column of the default CSV JTL format. If you change `jmeter.save.saveservice.*` properties or use sampler labels that contain commas, adjust the column number or use an XML JTL with your own check.

## GitLab and Jenkins

These run inside the image, so they clear the entrypoint (`entrypoint: [""]`, `args '--entrypoint='`) and call `jmeter` directly. It is on `PATH`.
