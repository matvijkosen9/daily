#!/usr/bin/env python3
import sys
import webview

url = sys.argv[1]
webview.create_window(
    "Preview",
    url,
    width=700,
    height=900,
    frameless=True,
)
webview.start()
