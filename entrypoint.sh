#!/bin/sh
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
