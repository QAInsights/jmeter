# Global ARG for JMeter version that can be used across all build stages
ARG JMETER_VERSION="5.6.3"
ARG TARGETARCH

# Java 21 LTS runtime per platform: Liberica on amd64 and arm64, Alpine's OpenJDK
# package on ppc64le and s390x, where Liberica publishes no Alpine image.
FROM bellsoft/liberica-openjre-alpine-musl:21 AS jre-amd64
FROM bellsoft/liberica-openjre-alpine-musl:21 AS jre-arm64
FROM alpine:3.25 AS jre-alpine
# The full JRE package adds libfontmanager, which the headless one lacks.
RUN apk add --no-cache openjdk21-jre
FROM jre-alpine AS jre-ppc64le
FROM jre-alpine AS jre-s390x

FROM jre-${TARGETARCH} AS builder

# Redeclare the ARG in the builder stage to make it accessible
ARG JMETER_VERSION

# Set build arguments for cmdrunner version, and plugin manager version
ARG JMETER_CMD_RUNNER_VERSION="2.3"
ARG JMETER_PLUGIN_MANAGER_VERSION="2.0"
ARG NASHORN_VERSION="15.7"

# Set build argument for JMeter plugins to be installed
ARG JMETER_PLUGINS="jpgc-udp=0.4"

# Set environment variable for JMeter home directory
ENV JMETER_HOME="/opt/apache/apache-jmeter-${JMETER_VERSION}"

# Download JMeter, extract it to /opt/apache, and remove the downloaded tarball
RUN wget -q https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-${JMETER_VERSION}.tgz -O /tmp/apache-jmeter-${JMETER_VERSION}.tgz \
    && mkdir -p /opt/apache \
    && tar -zxvf /tmp/apache-jmeter-${JMETER_VERSION}.tgz -C /opt/apache \
    && rm /tmp/apache-jmeter-${JMETER_VERSION}.tgz

# Set environment variables for JMeter bin directory
ENV JMETER_BIN="${JMETER_HOME}/bin"

# Copy shell scripts from the host to the image
COPY jmeter-plugin-install.sh /jmeter-plugin-install.sh
COPY cleanup.sh /cleanup.sh

# Make the shell scripts executable, install JMeter plugins, and clean up
RUN chmod +x /jmeter-plugin-install.sh /cleanup.sh \
    && /jmeter-plugin-install.sh ${JMETER_PLUGINS} \
    && /cleanup.sh \
    # Remove unnecessary files to reduce image size
    && rm -rf ${JMETER_HOME}/bin/*.bat \
    && rm -rf ${JMETER_HOME}/bin/*.cmd \
    && rm -rf ${JMETER_HOME}/docs \
    && rm -rf ${JMETER_HOME}/printable_docs \
    # Remove temporary files and caches
    && rm -rf /tmp/* /var/cache/apk/* \
    # Group 0 gets owner permissions, and the plugin folders are writable by any UID,
    # so JMETER_PLUGINS can install at runtime under --user "$(id -u):$(id -g)" too
    && chmod -R g=u ${JMETER_HOME} \
    && chmod a+w ${JMETER_HOME}/bin ${JMETER_HOME}/lib ${JMETER_HOME}/lib/ext

# Start with a clean Java 21 runtime for the final image
FROM jre-${TARGETARCH}

# Redeclare the ARG in the final stage to make it accessible
ARG JMETER_VERSION

# Set metadata for the image
LABEL Author="NaveenKumar Namachivayam"
LABEL Website="https://qainsights.com"
LABEL Description="A Light-weight Apache JMeter Dockerfile based on Alpaquita"
LABEL org.opencontainers.image.description="Multi-architecture Apache JMeter Docker image"
LABEL org.opencontainers.image.source="https://github.com/QAInsights/jmeter"

# Set environment variable for JMeter home directory
ENV JMETER_HOME="/opt/apache/apache-jmeter-${JMETER_VERSION}"
ENV JMETER_BIN="${JMETER_HOME}/bin"
ENV PATH="$PATH:$JMETER_BIN"

ARG JMETER_UID=1000
ARG JMETER_GID=1000

# Copy only the necessary JMeter files from the builder stage
COPY --from=builder --chown=${JMETER_UID}:0 ${JMETER_HOME} ${JMETER_HOME}

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Fonts for charts and PNG graphs (Graphs Generator, jpgc graphs)
RUN apk add --no-cache fontconfig font-dejavu

# Set the working directory to /jmeter
WORKDIR /jmeter

# Create user 'jmeter' with a fixed UID/GID. /jmeter is also group-0 writable
# so arbitrary UIDs (OpenShift, --user "$(id -u):0") can write results.
RUN addgroup -g ${JMETER_GID} jmeter \
    && adduser -D -u ${JMETER_UID} -G jmeter jmeter \
    && chown -R ${JMETER_UID}:0 /jmeter \
    && chmod -R g=u /jmeter

# Numeric USER lets Kubernetes runAsNonRoot verify the image is non-root
USER ${JMETER_UID}

# Set the entrypoint script
ENTRYPOINT ["/entrypoint.sh"]