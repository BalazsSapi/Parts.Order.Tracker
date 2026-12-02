# Builds the Worker WebJob zip for manual upload.
# Usage (repo root): .\scripts\build-webjob.ps1 -WebJobName sapi-worker
# Upload the zip at: https://<your-app>.scm.azurewebsites.net/ZipDeployUI

param(
	[string]$WebJobName = "sapi-worker",
	[string]$Project = "Worker/PartsOrderTracker.Worker/PartsOrderTracker.Worker.csproj",
	[string]$OutDir = "publish"
)

$ErrorActionPreference = "Stop"

$workerDir = Join-Path $OutDir "worker"
$packageDir = Join-Path $OutDir "webjob-package"
$jobDir = Join-Path $packageDir "App_Data/jobs/continuous/$WebJobName"
$zipPath = Join-Path $OutDir "worker-webjob.zip"

if (Test-Path $OutDir) { Remove-Item $OutDir -Recurse -Force }

dotnet publish $Project -c Release -o $workerDir

$runCmd = "@echo off`r`ncd /d `"%~dp0`"`r`nset DOTNET_CLI_TELEMETRY_OPTOUT=1`r`ndotnet `"%~dp0PartsOrderTracker.Worker.dll`"`r`n"
[System.IO.File]::WriteAllText((Join-Path $workerDir "run.cmd"), $runCmd)

New-Item -ItemType Directory -Path $jobDir -Force | Out-Null
Copy-Item "$workerDir/*" $jobDir -Recurse

Compress-Archive -Path "$packageDir/*" -DestinationPath $zipPath -Force
Write-Host "Created $zipPath"
