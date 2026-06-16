param(
  [int]$Port = 8787,
  [string]$HostName = "127.0.0.1",
  [string]$DataPath = ""
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($DataPath)) {
  $DataPath = Join-Path $PSScriptRoot "chat-relay-data.json"
}

$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $node) {
  throw "Node.js was not found. Install Node.js or start this project from a DevEco/Node-enabled terminal."
}

$serverScript = Join-Path $PSScriptRoot "chat-relay-server.mjs"
& $node.Source $serverScript --port $Port --host $HostName --data $DataPath
