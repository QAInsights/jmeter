# 🚀 Lightweight Apache JMeter Docker Image

[![Docker Pulls](https://img.shields.io/docker/pulls/qainsights/jmeter)](https://hub.docker.com/r/qainsights/jmeter)
[![Image Size](https://img.shields.io/docker/image-size/qainsights/jmeter/5.6.3)](https://hub.docker.com/r/qainsights/jmeter/tags)
[![Docker image](https://github.com/QAInsights/jmeter/actions/workflows/docker.yml/badge.svg)](https://github.com/QAInsights/jmeter/actions/workflows/docker.yml)
![JMeter 5.6.3](https://img.shields.io/badge/JMeter-5.6.3-D22128)
![Java 21 LTS](https://img.shields.io/badge/Java-21%20LTS-007396)
![Platforms](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64%20%7C%20ppc64le%20%7C%20s390x-2496ED)

This repository contains a Dockerfile for a lightweight Apache JMeter image. The Dockerfile is designed to be small and efficient, while still providing the full functionality of Apache JMeter.

If you author test plans in the desktop JMeter GUI before running them in Docker, try [Feather Wand Free](https://jmeter.ai/feather-wand-free/). It's a JMeter AI plugin with no API key needed to start. See [Feather Wand on GitHub](https://github.com/QAInsights/jmeter-ai) for installation and docs.

## ✨ Features

- Based on the small and secure Alpine Linux image.
- Leverages `bellsoft/liberica-openjre-alpine-musl:21` - Liberica JRE 21 LTS is free and 100% open-source Progressive Java Runtime for modern Java deployments. 
- Includes the Apache JMeter for load testing.
- Includes a script for installing JMeter plugins.
- Secured, it will run as `jmeter` - non-root.
- **Multi-architecture support** for `amd64` (x86_64), `arm64`, `ppc64le` and `s390x`.
- Optimized image size using multi-stage builds.

## ⚡ Quick Start

Pull the image from Docker Hub:

```bash
docker pull qainsights/jmeter
```

Run a test plan from the current folder and generate the HTML report:

```bash
docker run --rm -v "$(pwd)":/jmeter qainsights/jmeter -n -t test.jmx -l results.jtl -e -o report
```

On Windows PowerShell, use `${PWD}` instead of `$(pwd)`:

```powershell
docker run --rm -v "${PWD}:/jmeter" qainsights/jmeter -n -t test.jmx -l results.jtl -e -o report
```

`results.jtl`, `jmeter.log` and `report/index.html` are written next to your test plan. Every argument after the image name is passed straight to `jmeter`, so any JMeter CLI option works (`-J`, `-G`, `-q`, `-R`, ...). The container exits with JMeter's exit code, so CI jobs fail when the run fails.

On Linux, if your user ID is not 1000, add `--user "$(id -u):$(id -g)"` so the container can write results to the mounted folder.

## 🔄 Switching from justb4/jmeter

`justb4/jmeter` has not been updated since September 2022. This image accepts the same `docker run` arguments, the same `/plugins` folder and the same `JVM_XMS`, `JVM_XMX` and `JVM_XMN` variables, so most pipelines only need a new image name:

```diff
- docker run --rm -v "$PWD":/tests justb4/jmeter -n -t /tests/test.jmx -l /tests/results.jtl
+ docker run --rm -v "$PWD":/tests qainsights/jmeter:5.6.3 -n -t /tests/test.jmx -l /tests/results.jtl
```

| | `justb4/jmeter` | `qainsights/jmeter` |
| --- | --- | --- |
| JMeter | 5.5 | 5.6.3 |
| Java | 8 | 21 LTS (Groovy for JSR223; no JavaScript engine, see below) |
| Platforms | amd64 | amd64, arm64, ppc64le, s390x |
| Arguments | Passed to `jmeter` | Passed to `jmeter` |
| Exit code | JMeter's | JMeter's |
| Plugin JARs | Copied from `/plugins` (`JMETER_CUSTOM_PLUGINS_FOLDER`) | Same, or `JMETER_PLUGINS=<ids>` |
| Heap | `JVM_XMS`, `JVM_XMX`, `JVM_XMN` in MB; defaults to 80% of free memory | Same variables, or `HEAP`; the maximum defaults to 1 GB (or `JVM_XMS` if larger) |
| User | root | `jmeter`, UID 1000 |
| Working directory | `/opt/apache-jmeter-5.5` | `/jmeter` |
| Time zone | `TZ`, default `Europe/Amsterdam` | `TZ`, default UTC |

Check these when you switch:

- On Linux, add `--user "$(id -u):$(id -g)"` so the non-root container can write results to the mounted folder.
- Relative paths now resolve against `/jmeter`, not the JMeter home folder. Mount your plans at `/jmeter`, or keep using absolute paths such as `/tests/test.jmx`.
- Set `JVM_XMX` (or `HEAP`) explicitly if you relied on the automatic 80% heap.
- The image has no JavaScript engine (Java 15+ dropped Nashorn). Switch JSR223 elements from `javascript` to `groovy`, which ships with JMeter and runs faster. `${__javaScript()}` and If Controller JavaScript conditions fall back to JMeter's bundled Rhino, which handles plain expressions but not Nashorn-only calls such as `Java.type`; use `${__groovy()}` or `${__jexl3()}` instead. If you must keep JavaScript, put `nashorn-core-15.7.jar` and the `asm-commons`, `asm-tree` and `asm-util` JARs matching JMeter's `asm` version (9.6 in JMeter 5.6.3) in your `/plugins` folder.

## 🎉 Image Size

Compressed sizes reported by Docker Hub (December 2026):

| Image | JMeter | Java | Size (amd64) | Platforms | Last updated |
| --- | --- | --- | --- | --- | --- |
| `qainsights/jmeter:5.6.3` | 5.6.3 | 21 LTS | 134 MB | amd64, arm64, ppc64le, s390x | Weekly |
| `alpine/jmeter:latest` | 5.6.3 | 8 | 163 MB | amd64, arm64, arm, ppc64le, s390x | November 2026 |
| `justb4/jmeter:latest` | 5.5 | 8 | 159 MB | amd64 | September 2022 |

##  🐳 Building the Image

To build the Docker image yourself, run the following command in the directory containing the Dockerfile:

```bash
docker build -t my-jmeter-image .
```

To run JMeter using the built image:

```bash
docker run --rm -v /path/to/your/test:/tests my-jmeter-image -n -t /tests/your-test.jmx -l /tests/results.jtl
```
Replace /path/to/your/test with the path to the directory containing your JMeter test, and your-test.jmx with the name of your JMeter test file. `-n` runs JMeter in non-GUI mode, which is required inside a container.

## 🏗️ Multi-Architecture Support

This Docker image supports multiple CPU architectures, allowing it to run on various platforms including:
- x86_64 / AMD64 (standard Intel/AMD processors)
- ARM64 (Apple M1/M2/M3, AWS Graviton, Raspberry Pi 4, etc.)
- ppc64le (IBM Power) and s390x (IBM Z, LinuxONE), using Alpine's OpenJDK 21 runtime

### Building Multi-Architecture Images

A shell script is provided to build multi-architecture images:

```bash
# Make the script executable
chmod +x build-multiarch.sh

# Show help and available options
./build-multiarch.sh --help

# Build and push multi-architecture image
./build-multiarch.sh --name jmeter --tag 5.6.3 --registry your-registry/ --push
```

The script supports the following options:
- `-h, --help`: Show help message
- `-n, --name NAME`: Set image name (default: jmeter)
- `-t, --tag TAG`: Set image tag (default: latest)
- `-r, --registry REGISTRY`: Set registry (default: none)
- `-p, --platforms PLATFORMS`: Set platforms (default: linux/amd64,linux/arm64,linux/ppc64le,linux/s390x)
- `--push`: Push image to registry
- `--load`: Load image to local Docker (only works with single platform)

##  🐳 🐳 Advanced Usage

### 📦 Installing JMeter plugins

Set `JMETER_PLUGINS` to a comma-separated list of [Plugins Manager](https://jmeter-plugins.org/wiki/PluginsManager/) IDs. The container installs them before the test starts, so no rebuild is needed. Add `=version` to pin a version.

```bash
docker run --rm -e JMETER_PLUGINS="jpgc-casutg,jpgc-dummy=0.4" -v "$PWD":/jmeter qainsights/jmeter -n -t test.jmx -l results.jtl
```

The container exits with code 1 if a plugin cannot be installed. Runtime installs download on every start; to bake plugins into your own image, build with the `JMETER_PLUGINS` build argument instead:

```bash
docker build --build-arg JMETER_PLUGINS="jpgc-udp=0.4,jpgc-dummy" -t my-jmeter .
```

### 🧠 Heap and JVM options

The `jmeter` launcher reads `HEAP` and `JVM_ARGS` from the environment. The default heap is `-Xms1g -Xmx1g -XX:MaxMetaspaceSize=256m`.

```bash
docker run --rm -e HEAP="-Xms2g -Xmx2g" -e JVM_ARGS="-Duser.timezone=UTC" -v "$PWD":/jmeter qainsights/jmeter -n -t test.jmx -l results.jtl
```

### 📊 HTML report

Add `-e -o <folder>` to generate the dashboard after the run, and `-f` to overwrite results from a previous run:

```bash
docker run --rm -v "$PWD":/jmeter qainsights/jmeter -n -t test.jmx -l results.jtl -f -e -o report
```

### 🔧 Optimizing Image Size

The Dockerfile uses several techniques to minimize the image size:

1. Multi-stage builds to separate build dependencies from runtime
2. Removal of unnecessary files (documentation, Windows batch files)
3. Cleanup of temporary files and package caches
4. Minimal plugin installation

## 🏷️ Image Tags and Publishing

Every push to `main`, and a weekly scheduled run (Mondays 04:00 UTC), runs [`.github/workflows/docker.yml`](.github/workflows/docker.yml). The weekly run pulls the latest base image so security fixes reach the published tags without waiting for a code change. Each run:

1. Builds the image and runs [`tests/smoke.sh`](tests/smoke.sh) (a one-sample test plan plus HTML report).
2. Builds `linux/amd64`, `linux/arm64`, `linux/ppc64le` and `linux/s390x` and pushes them to Docker Hub (`qainsights/jmeter`) and GHCR (`ghcr.io/qainsights/jmeter`).

Tags follow the JMeter version in the Dockerfile: `latest`, `5.6.3`, `5.6` and `5`. Pin a full version such as `qainsights/jmeter:5.6.3` in CI.

The `-plugins` variant (`latest-plugins`, `5.6.3-plugins`, `5.6-plugins`, `5-plugins`) adds the popular plugins so test plans that use them run without `JMETER_PLUGINS`:

- `jpgc-standard`: Custom Thread Groups, Dummy Sampler, Flexible File Writer, Inter-Thread Communication, Custom Functions, PerfMon, Throughput Shaping Timer
- `jpgc-graphs-basic` and `jpgc-graphs-additional`
- `bzm-parallel` (Parallel Controller) and `bzm-random-csv` (Random CSV Data Set)

```bash
docker run --rm -v "$PWD":/jmeter qainsights/jmeter:5.6.3-plugins -n -t test.jmx -l results.jtl
```

Pull requests run the build and smoke test without pushing. Publishing to Docker Hub needs the `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` repository secrets; without them, the workflow pushes to GHCR only. On each publish the workflow also copies this README and a short description to the Docker Hub repository page; that step needs the token to have the Read, Write, Delete scope and is skipped with a warning otherwise. Each published image also carries an SBOM and max-mode provenance attestation, is signed with keyless cosign, and is scanned with Trivy (critical and high fixable CVEs are uploaded to GitHub code scanning). Verify a signature with `cosign verify ghcr.io/qainsights/jmeter:5.6.3 --certificate-identity https://github.com/QAInsights/jmeter/.github/workflows/docker.yml@refs/heads/main --certificate-oidc-issuer https://token.actions.githubusercontent.com`.

## 📂 Examples

The [`examples/`](examples) folder has a ready-to-run HTTP test plan that reads its request data from a CSV file and produces an HTML report. See [examples/README.md](examples/README.md).

## 🌐 Distributed Mode

The [`distributed/`](distributed) folder has a Docker Compose setup with one controller and two workers. See [distributed/README.md](distributed/README.md).

## ☸️ Kubernetes

The [`kubernetes/`](kubernetes) folder has Kustomize manifests that run a controller Job against a StatefulSet of workers. See [kubernetes/README.md](kubernetes/README.md).

## 🔁 CI Templates

The [`ci/`](ci) folder has ready-to-copy pipelines for GitHub Actions, GitLab CI, Azure DevOps and Jenkins that fail the build when any sample fails. See [ci/README.md](ci/README.md).

# 💻 Contributing
Contributions are welcome! Please feel free to submit a Pull Request.
