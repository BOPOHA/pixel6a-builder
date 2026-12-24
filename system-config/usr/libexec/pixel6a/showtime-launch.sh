#!/usr/bin/bash
# SPDX-License-Identifier: MIT
set -euo pipefail

plugin=/usr/lib64/pixel6a-gstreamer-v4l2
if [[ -r $plugin/libgstvideo4linux2.so &&
    $(rpm -q --qf '%{VERSION}' gstreamer1-plugins-good) == 1.28.10 ]]; then
    # Use the matching seek fix only in Showtime.
    cache=${XDG_CACHE_HOME:-$HOME/.cache}/gstreamer-1.0
    mkdir -p -- "$cache"
    export GST_REGISTRY=$cache/pixel6a-showtime-1.28.10.bin
    export GST_PLUGIN_PATH_1_0=$plugin${GST_PLUGIN_PATH_1_0:+:$GST_PLUGIN_PATH_1_0}
fi
exec /usr/bin/showtime "$@"
