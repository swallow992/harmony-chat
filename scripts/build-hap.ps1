param(
  [string]$Module = 'entry'
)

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir
. (Join-Path $scriptDir 'harmony-env.ps1')

Push-Location $projectRoot
try {
  & 'E:\DevEco Studio\tools\hvigor\bin\hvigorw.bat' --mode module -p "module=$Module" assembleHap --no-daemon
  if ($LASTEXITCODE -ne 0) {
    throw "hvigor build failed with exit code $LASTEXITCODE"
  }
} finally {
  Pop-Location
}
