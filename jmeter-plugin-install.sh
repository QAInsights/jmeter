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

# Java 15+ no longer bundles Nashorn; add it so JSR223 "javascript" scripts keep working.
echo "Downloading Nashorn ${NASHORN_VERSION}..."
retry wget -q -O "${JMETER_HOME}/lib/nashorn-core-${NASHORN_VERSION}.jar" "https://repo1.maven.org/maven2/org/openjdk/nashorn/nashorn-core/${NASHORN_VERSION}/nashorn-core-${NASHORN_VERSION}.jar"
ASM_VERSION="$(basename "${JMETER_HOME}"/lib/asm-[0-9]*.jar .jar | sed 's/^asm-//')"
for artifact in asm-commons asm-tree asm-util; do
    retry wget -q -O "${JMETER_HOME}/lib/${artifact}-${ASM_VERSION}.jar" "https://repo1.maven.org/maven2/org/ow2/asm/${artifact}/${ASM_VERSION}/${artifact}-${ASM_VERSION}.jar"
done

java -cp "${PLUGIN_MANAGER_JAR}" org.jmeterplugins.repository.PluginManagerCMDInstaller

# Comma-separated list of plugins, e.g. "jpgc-udp=0.4,jpgc-dummy"
IFS=","
set -- $1

for item in "$@"; do
    retry java -jar "${CMDRUNNER_JAR}" --tool org.jmeterplugins.repository.PluginManagerCMD install "$item"
done

chmod a+x "${JMETER_HOME}"/bin/*.sh
