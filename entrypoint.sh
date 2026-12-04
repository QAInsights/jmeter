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
