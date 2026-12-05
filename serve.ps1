param(
  [int]$Port = 8080
)

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Prefix = "http://localhost:$Port/"

$MimeTypes = @{
  ".html" = "text/html; charset=utf-8"
  ".css"  = "text/css; charset=utf-8"
  ".js"   = "application/javascript; charset=utf-8"
  ".json" = "application/json; charset=utf-8"
  ".svg"  = "image/svg+xml"
  ".png"  = "image/png"
  ".jpg"  = "image/jpeg"
  ".ico"  = "image/x-icon"
  ".mp3"  = "audio/mpeg"
}

$Listener = New-Object System.Net.HttpListener
$Listener.Prefixes.Add($Prefix)
$Listener.Start()

Write-Host "Quran Warsh site running at $Prefix"
Write-Host "Serving directory: $Root"

try {
  while ($Listener.IsListening) {
    $Context = $Listener.GetContext()
    $Request = $Context.Request
    $Response = $Context.Response

    $RelPath = [System.Uri]::UnescapeDataString($Request.Url.AbsolutePath.TrimStart('/'))
    if ([string]::IsNullOrWhiteSpace($RelPath)) {
      $RelPath = "index.html"
    }

    $Candidate = [System.IO.Path]::GetFullPath((Join-Path $Root $RelPath))
    $RootFull = [System.IO.Path]::GetFullPath($Root)

    if (-not $Candidate.StartsWith($RootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
      $Response.StatusCode = 403
      $Response.Close()
      continue
    }

    if ((Test-Path $Candidate) -and -not (Get-Item $Candidate).PSIsContainer) {
      $Ext = [System.IO.Path]::GetExtension($Candidate).ToLowerInvariant()
      $Response.ContentType = if ($MimeTypes.ContainsKey($Ext)) { $MimeTypes[$Ext] } else { "application/octet-stream" }
      $Bytes = [System.IO.File]::ReadAllBytes($Candidate)
      $Response.ContentLength64 = $Bytes.Length
      $Response.OutputStream.Write($Bytes, 0, $Bytes.Length)
    } else {
      $Response.StatusCode = 404
      $Msg = [System.Text.Encoding]::UTF8.GetBytes("404 - Not Found")
      $Response.ContentType = "text/plain; charset=utf-8"
      $Response.ContentLength64 = $Msg.Length
      $Response.OutputStream.Write($Msg, 0, $Msg.Length)
    }
    $Response.Close()
  }
} finally {
  $Listener.Stop()
}
