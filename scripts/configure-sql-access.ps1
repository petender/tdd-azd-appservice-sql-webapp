$ErrorActionPreference = 'Stop'
& dotnet run --project ./scripts/SqlBootstrap/SqlBootstrap.csproj --configuration Release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
