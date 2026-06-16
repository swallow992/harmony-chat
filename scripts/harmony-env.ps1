$DevEcoHome = 'E:\DevEco Studio'
$DevEcoNode = Join-Path $DevEcoHome 'tools\node'
$DevEcoOhpm = Join-Path $DevEcoHome 'tools\ohpm\bin'
$DevEcoHvigor = Join-Path $DevEcoHome 'tools\hvigor\bin'
$DevEcoSdk = Join-Path $DevEcoHome 'sdk'
$DefaultSdk = Join-Path $DevEcoSdk 'default'
$OpenHarmonySdk = Join-Path $DefaultSdk 'openharmony'

foreach ($path in @($DevEcoHome, $DevEcoNode, $DevEcoOhpm, $DevEcoHvigor, $DevEcoSdk, $OpenHarmonySdk)) {
  if (-not (Test-Path -LiteralPath $path)) {
    throw "Required Harmony path was not found: $path"
  }
}

$env:DEVECO_SDK_HOME = $DevEcoSdk
$env:HOS_SDK_HOME = $DefaultSdk
$env:OHOS_SDK_HOME = $OpenHarmonySdk
$env:PATH = "$DevEcoNode;$DevEcoOhpm;$DevEcoHvigor;$env:PATH"

Write-Host "Harmony build environment configured for this PowerShell session."
