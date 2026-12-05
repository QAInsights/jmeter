#!/bin/sh
set -e

# Maven Central, then Google's Maven Central mirror (repo1 rate-limits shared CI runners with HTTP 429).
MAVEN_MIRRORS="https://repo1.maven.org/maven2 https://maven-central.storage-download.googleapis.com/maven2"
CMDRUNNER_JAR="${JMETER_HOME}/lib/cmdrunner-${JMETER_CMD_RUNNER_VERSION}.jar"
PLUGIN_MANAGER_JAR="${JMETER_HOME}/lib/ext/jmeter-plugins-manager-${JMETER_PLUGIN_MANAGER_VERSION}.jar"

retry() {
    for attempt in 1 2 3 4 5; do
        "$@" && return 0
        echo "Attempt ${attempt} failed, retrying in $((attempt * 5))s..."
        sleep $((attempt * 5))
    done
    return 1
}

# maven_get <path under maven2/> <destination>
maven_get() {
    for base in ${MAVEN_MIRRORS}; do
        wget -q -O "$2" "${base}/$1" && return 0
        echo "Download from ${base} failed."
    done
    return 1
}

echo "Downloading CMDRunner ${JMETER_CMD_RUNNER_VERSION}..."
retry maven_get "kg/apc/cmdrunner/${JMETER_CMD_RUNNER_VERSION}/cmdrunner-${JMETER_CMD_RUNNER_VERSION}.jar" "${CMDRUNNER_JAR}"

echo "Downloading Plugin Manager ${JMETER_PLUGIN_MANAGER_VERSION}..."
retry maven_get "kg/apc/jmeter-plugins-manager/${JMETER_PLUGIN_MANAGER_VERSION}/jmeter-plugins-manager-${JMETER_PLUGIN_MANAGER_VERSION}.jar" "${PLUGIN_MANAGER_JAR}"


java -cp "${PLUGIN_MANAGER_JAR}" org.jmeterplugins.repository.PluginManagerCMDInstaller

# Comma-separated list of plugins, e.g. "jpgc-udp=0.4,jpgc-dummy"
IFS=","
set -- $1

for item in "$@"; do
    retry java -jar "${CMDRUNNER_JAR}" --tool org.jmeterplugins.repository.PluginManagerCMD install "$item"
done

chmod a+x "${JMETER_HOME}"/bin/*.sh
