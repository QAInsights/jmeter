#!/bin/sh
if [ -n "${JMETER_PLUGINS}" ]; then
    echo "Installing JMeter plugins: ${JMETER_PLUGINS}"
    if ! PluginsManagerCMD.sh install "${JMETER_PLUGINS}"; then
        echo "Plugin installation failed."
        exit 1
    fi
    # Plugins Manager hands the JAR moves to a background SafeDeleter process; wait for it.
    while pgrep -f SafeDeleter >/dev/null 2>&1; do
        sleep 1
    done
fi

# justb4/jmeter compatibility: copy plugin JARs from a mounted folder.
PLUGINS_FOLDER="${JMETER_CUSTOM_PLUGINS_FOLDER:-/plugins}"
if [ -d "${PLUGINS_FOLDER}" ]; then
    for jar in "${PLUGINS_FOLDER}"/*.jar; do
        [ -f "${jar}" ] || continue
        cp "${jar}" "${JMETER_HOME}/lib/ext/" || exit 1
    done
fi

# justb4/jmeter compatibility: JVM_XMS, JVM_XMX and JVM_XMN in MB set the heap unless HEAP is set.
if [ -z "${HEAP}" ] && [ -n "${JVM_XMS}${JVM_XMX}${JVM_XMN}" ]; then
    # Without JVM_XMX, keep JMeter's 1 GB maximum (or JVM_XMS if larger) instead of the JVM default.
    xmx="${JVM_XMX:-1024}"
    if [ -z "${JVM_XMX}" ] && [ -n "${JVM_XMS}" ] && [ "${JVM_XMS}" -gt "${xmx}" ]; then
        xmx="${JVM_XMS}"
    fi
    HEAP="-Xms${JVM_XMS:-${xmx}}m -Xmx${xmx}m${JVM_XMN:+ -Xmn${JVM_XMN}m} -XX:MaxMetaspaceSize=256m"
    export HEAP
fi

echo "Execution is being started"
echo "**************************"
jmeter "$@"
status=$?
echo "**************************"
if [ "$status" -eq 0 ]; then
    echo "Execution has been completed, please check the artifacts to download the results."
else
    echo "Execution failed with exit code $status."
fi
exit "$status"
