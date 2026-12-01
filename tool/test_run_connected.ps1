$ErrorActionPreference = 'Stop'
# No actual Flutter, network, hosted credentials, or Android SDK is used here.
$temporaryRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$fixtureRoot = Join-Path $temporaryRoot ('heritage-run-script-' + [guid]::NewGuid().ToString('N'))
$fixtureTool = Join-Path $fixtureRoot 'digital-heritage-flutter\tool'
$fixtureBackend = Join-Path $fixtureRoot 'digital-heritage-app-bilingual'
$fixtureBin = Join-Path $fixtureRoot 'bin'
New-Item -ItemType Directory -Path $fixtureTool,$fixtureBackend,$fixtureBin | Out-Null
try {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'run_connected.ps1') -Destination $fixtureTool
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'test_support\flutter.bat') -Destination $fixtureBin
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'test_support\public-config.fixture') -Destination (Join-Path $fixtureBackend '.env.local')
    $cases = @(@('apk',0),@('web',0),@('run',0),@('apk',7),@('web',9))
    foreach ($case in $cases) {
        $startInfo = New-Object Diagnostics.ProcessStartInfo
        $startInfo.FileName = Join-Path $PSHOME 'powershell.exe'
        $scriptPath = Join-Path $fixtureTool 'run_connected.ps1'
        $startInfo.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $scriptPath + '" -Action ' + $case[0]
        $startInfo.UseShellExecute = $false
        $startInfo.CreateNoWindow = $true
        $startInfo.RedirectStandardOutput = $true
        $startInfo.RedirectStandardError = $true
        $startInfo.EnvironmentVariables['PATH'] = $fixtureBin + ';' + $env:PATH
        $startInfo.EnvironmentVariables['HERITAGE_TEST_FLUTTER_EXIT'] = [string]$case[1]
        $process = [Diagnostics.Process]::Start($startInfo)
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit(30000)) {
            $process.Kill()
            throw 'Synthetic run-script test timed out.'
        }
        $output = $stdout.Result + $stderr.Result
        if ($output -notmatch 'synthetic Flutter/Gradle warning') {
            throw ('Warning fixture did not run correctly: ' + $output)
        }
        if ($case[1] -eq 0) {
            if ($process.ExitCode -ne 0) { throw "Warning-only $($case[0]) incorrectly failed." }
        } else {
            if ($process.ExitCode -eq 0 -or $output -notmatch "Flutter command failed with exit code $($case[1])") {
                throw 'A genuine build failure was not propagated.'
            }
        }
        Write-Output "PASS: $($case[0]), native exit $($case[1]); warning visible, exit status correct."
        $process.Dispose()
    }
    Write-Output 'All 5 connected-run script tests passed.'
} finally {
    # Validate the exact task-created path before recursive cleanup on Windows.
    $resolvedFixture = [IO.Path]::GetFullPath($fixtureRoot)
    if ($resolvedFixture.StartsWith($temporaryRoot, [StringComparison]::OrdinalIgnoreCase) -and
        (Split-Path -Leaf $resolvedFixture) -match '^heritage-run-script-[a-f0-9]{32}$') {
        Remove-Item -LiteralPath $resolvedFixture -Recurse -Force
    } else { throw 'Refused cleanup outside the task-created fixture directory.' }
}
