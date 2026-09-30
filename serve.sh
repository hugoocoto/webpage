#!/usr/bin/env bash

cd "$(dirname "$0")"
make || exit 1
cd content
(sleep 1; open "http://127.0.0.1:8000/index.html" >/dev/null 2>&1 || xdg-open "http://127.0.0.1:8000/index.html" >/dev/null 2>&1) &
python3 -m http.server 8000
