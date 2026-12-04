# 🚀 Lightweight Apache JMeter Docker Image

This repository contains a Dockerfile for a lightweight Apache JMeter image. The Dockerfile is designed to be small and efficient, while still providing the full functionality of Apache JMeter.

## ✨ Features

- Based on the small and secure Alpine Linux image.
- Leverages `bellsoft/liberica-openjre-alpine:21` - Liberica JRE 21 LTS is free and 100% open-source Progressive Java Runtime for modern Java deployments. 
- Includes the Apache JMeter for load testing.
- Includes a script for installing JMeter plugins.
- Secured, it will run as `jmeter` - non-root.
- **Multi-architecture support** for both `amd64` (x86_64) and `arm64` platforms.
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

## 🎉 Image Size

- Compressed Size: 151.78 MB
- Uncompressed Size: 209.71 MB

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
- `-p, --platforms PLATFORMS`: Set platforms (default: linux/amd64,linux/arm64)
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
2. Builds `linux/amd64` and `linux/arm64` and pushes them to Docker Hub (`qainsights/jmeter`) and GHCR (`ghcr.io/qainsights/jmeter`).

Tags follow the JMeter version in the Dockerfile: `latest`, `5.6.3`, `5.6` and `5`. Pin a full version such as `qainsights/jmeter:5.6.3` in CI.

Pull requests run the build and smoke test without pushing. Publishing to Docker Hub needs the `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` repository secrets; without them, the workflow pushes to GHCR only. On each publish the workflow also copies this README and a short description to the Docker Hub repository page; that step needs the token to have the Read, Write, Delete scope and is skipped with a warning otherwise.

## 📂 Examples

The [`examples/`](examples) folder has a ready-to-run HTTP test plan that reads its request data from a CSV file and produces an HTML report. See [examples/README.md](examples/README.md).

## 🌐 Distributed Mode

The [`distributed/`](distributed) folder has a Docker Compose setup with one controller and two workers. See [distributed/README.md](distributed/README.md).

# 💻 Contributing
Contributions are welcome! Please feel free to submit a Pull Request.
