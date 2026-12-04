#!/bin/sh
# LICENSE, NOTICE and licenses/ are kept: Apache License 2.0 requires them in redistributions.
echo "Cleaning Up ..."
rm -rf  ${JMETER_HOME}/README.md \
        ${JMETER_HOME}/printable_docs \
        ${JMETER_HOME}/docs \
        /var/lib/{apt,dpkg,cache,log}/*
echo "Cleaning Done."
