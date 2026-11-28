#!/bin/bash
java_cmd=java
if [ -n "${JAVA_HOME:-}" ]; then
    java_cmd="$JAVA_HOME/bin/java"
fi

exec "$java_cmd" \
    --add-opens=java.base/java.lang=ALL-UNNAMED \
    --add-opens=java.base/java.net=ALL-UNNAMED \
    -cp "gitblit.jar:ext/*" com.gitblit.GitBlitServer --baseFolder data "$@"
