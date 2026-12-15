#!/bin/bash
cd "$(dirname "$0")"
URL="http://localhost:8000/index.html"
(sleep 2; (open "$URL" || xdg-open "$URL") >/dev/null 2>&1) &
if command -v python3 >/dev/null 2>&1 && python3 -c "pass" 2>/dev/null; then exec python3 start.py
elif command -v ruby >/dev/null 2>&1; then exec ruby -run -e httpd . -p 8000
elif command -v php >/dev/null 2>&1; then exec php -S localhost:8000
else echo "No web server tool found. Install Python 3, or upload this folder to a web host."; read -p "Press Enter"; fi
