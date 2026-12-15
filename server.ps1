$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$port = 8000
$mime = @{
  '.html'='text/html'; '.js'='text/javascript'; '.wasm'='application/wasm'; '.png'='image/png';
  '.json'='application/json'; '.txt'='text/plain'
}
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$port/")
try { $l.Start() } catch { Write-Host "Could not start on port $port. Is the game already running in another window?"; Read-Host "Press Enter to close"; exit 1 }
Write-Host "Game running at http://localhost:$port/index.html"
Write-Host "Keep this window open while you play. Close it to stop."
Start-Process "http://localhost:$port/index.html"
while ($l.IsListening) {
  $ctx = $l.GetContext()
  try {
    $rel = [System.Uri]::UnescapeDataString($ctx.Request.Url.LocalPath).TrimStart('/')
    if ($rel -eq '') { $rel = 'index.html' }
    $full = [System.IO.Path]::GetFullPath((Join-Path $root $rel))
    if ($full.StartsWith($root) -and (Test-Path $full -PathType Leaf)) {
      $ext = [System.IO.Path]::GetExtension($full).ToLower()
      $ctx.Response.ContentType = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { 'application/octet-stream' }
      $ctx.Response.AddHeader('Cache-Control', 'no-cache')
      $fs = [System.IO.File]::OpenRead($full)
      $ctx.Response.ContentLength64 = $fs.Length
      $fs.CopyTo($ctx.Response.OutputStream)
      $fs.Close()
    } else {
      $ctx.Response.StatusCode = 404
    }
  } catch { }
  try { $ctx.Response.OutputStream.Close() } catch { }
}
