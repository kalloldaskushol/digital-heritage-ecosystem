param(
    [ValidateSet('run', 'web', 'apk')][string]$Action = 'run',
    [string]$Device = 'web-server',
    [ValidateRange(1024, 65535)][int]$Port = 5003,
    [string]$ChatUrl
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$referenceCandidates = @(
    (Join-Path (Split-Path -Parent $projectRoot) 'digital-heritage-app-bilingual\.env.local'),
    (Join-Path (Split-Path -Parent $projectRoot) 'digital-heritage-app\.env.local')
)
$referenceFile = $referenceCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $referenceFile) { throw 'The Next.js .env.local file is unavailable. Supply public Flutter configuration manually as described in README.' }
$publicConfig = @{}
foreach ($line in Get-Content -LiteralPath $referenceFile) {
    if ($line -match '^(NEXT_PUBLIC_SUPABASE_URL|NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY)=(.*)$') {
        $publicConfig[$matches[1]] = $matches[2].Trim().Trim('"').Trim("'")
    }
}
$publicUrl = $publicConfig['NEXT_PUBLIC_SUPABASE_URL']
$publicKey = $publicConfig['NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY']
if (-not $publicUrl -or -not $publicKey -or -not $publicKey.StartsWith('sb_publishable_')) {
    throw 'Missing HTTPS URL or publishable client key. Never use a service-role or secret key in Flutter.'
}
if (([uri]$publicUrl).Scheme -ne 'https') { throw 'HTTPS is required.' }
$flutterArguments = switch ($Action) {
    'run' { @('run', '-d', $Device) }
    'web' { @('build', 'web', '--release', '--no-web-resources-cdn', '--no-wasm-dry-run') }
    'apk' { @('build', 'apk', '--debug') }
}
$flutterArguments += @("--dart-define=SUPABASE_URL=$publicUrl", "--dart-define=SUPABASE_PUBLISHABLE_KEY=$publicKey")
if ($ChatUrl) {
    $chatOrigin = [uri]$ChatUrl
    if (!$chatOrigin.IsAbsoluteUri -or $chatOrigin.UserInfo -or $chatOrigin.Query -or $chatOrigin.Fragment -or
        $chatOrigin.AbsolutePath -ne '/' -or
        ($chatOrigin.Scheme -ne 'https' -and !($chatOrigin.Scheme -eq 'http' -and $chatOrigin.IsLoopback))) {
        throw 'ChatUrl must be an HTTPS origin or a local loopback HTTP origin.'
    }
    $flutterArguments += "--dart-define=HERITAGE_CHAT_URL=$ChatUrl"
}
if ($Action -eq 'run' -and $Device -eq 'web-server') {
    $flutterArguments += @('--web-hostname=127.0.0.1', "--web-port=$Port")
    Write-Output "When Flutter reports ready, open http://127.0.0.1:$Port in Edge or Chrome. Keep this terminal open."
}
Push-Location -LiteralPath $projectRoot
try {
    # Resolve first under Stop: a missing executable must not reuse a stale
    # LASTEXITCODE. Windows PowerShell wraps native stderr as error records,
    # even for successful Gradle/Flutter warnings. Keep those visible without
    # treating them as a failed build; the native exit code is authoritative.
    $flutterCommand = Get-Command flutter -CommandType Application -ErrorAction Stop | Select-Object -First 1
    $savedErrorPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        & $flutterCommand.Source @flutterArguments
        $flutterExitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $savedErrorPreference
    }
    if ($flutterExitCode -ne 0) { throw "Flutter command failed with exit code $flutterExitCode." }
} finally { Pop-Location }
