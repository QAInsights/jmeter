#!/bin/sh
set -e

MAVEN_REPO="https://repo1.maven.org/maven2/kg/apc"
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

echo "Downloading CMDRunner ${JMETER_CMD_RUNNER_VERSION}..."
retry wget -q -O "${CMDRUNNER_JAR}" "${MAVEN_REPO}/cmdrunner/${JMETER_CMD_RUNNER_VERSION}/cmdrunner-${JMETER_CMD_RUNNER_VERSION}.jar"

echo "Downloading Plugin Manager ${JMETER_PLUGIN_MANAGER_VERSION}..."
retry wget -q -O "${PLUGIN_MANAGER_JAR}" "${MAVEN_REPO}/jmeter-plugins-manager/${JMETER_PLUGIN_MANAGER_VERSION}/jmeter-plugins-manager-${JMETER_PLUGIN_MANAGER_VERSION}.jar"

java -cp "${PLUGIN_MANAGER_JAR}" org.jmeterplugins.repository.PluginManagerCMDInstaller

# Comma-separated list of plugins, e.g. "jpgc-udp=0.4,jpgc-dummy"
IFS=","
set -- $1

for item in "$@"; do
    retry java -jar "${CMDRUNNER_JAR}" --tool org.jmeterplugins.repository.PluginManagerCMD install "$item"
done

chmod a+x "${JMETER_HOME}"/bin/*.sh
