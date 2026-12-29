#!/bin/sh
set -eu
exec dotnet run --project ./scripts/SqlBootstrap/SqlBootstrap.csproj --configuration Release
