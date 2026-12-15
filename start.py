import http.server, socketserver, webbrowser, os, threading
os.chdir(os.path.dirname(os.path.abspath(__file__)))
PORT = 8000
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()
H.extensions_map.update({".wasm": "application/wasm", ".js": "text/javascript"})
socketserver.TCPServer.allow_reuse_address = True
with socketserver.ThreadingTCPServer(("", PORT), H) as s:
    url = f"http://localhost:{PORT}/index.html"
    print("Game running at", url, "\nKeep this window open. Press Ctrl+C to stop.")
    threading.Timer(1, lambda: webbrowser.open(url)).start()
    s.serve_forever()
