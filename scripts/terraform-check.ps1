param(
    [ValidateSet("dev", "test", "prod")]
    [string]$Environment = "dev"
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot

terraform -chdir="$Root" fmt -check -recursive
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

terraform -chdir="$Root/environments/$Environment" init -backend=false
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

terraform -chdir="$Root/environments/$Environment" validate
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
