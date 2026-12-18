$ErrorActionPreference = 'Stop'

$envPath = Join-Path (Split-Path -Parent $PSScriptRoot) '.env'
$content = [System.IO.File]::ReadAllText($envPath)
$pattern = '(?m)^GENIEACS_UI_JWT_SECRET=(.*)$'
$match = [System.Text.RegularExpressions.Regex]::Match($content, $pattern)

if ($match.Success -and -not [string]::IsNullOrWhiteSpace($match.Groups[1].Value)) {
    exit 0
}

$bytes = New-Object byte[] 32
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
try {
    $rng.GetBytes($bytes)
} finally {
    $rng.Dispose()
}
$secret = -join ($bytes | ForEach-Object { $_.ToString('x2') })

if ($match.Success) {
    $content = [System.Text.RegularExpressions.Regex]::Replace(
        $content,
        $pattern,
        "GENIEACS_UI_JWT_SECRET=$secret"
    )
} else {
    $content = $content.TrimEnd() + "`nGENIEACS_UI_JWT_SECRET=$secret`n"
}

$encoding = New-Object System.Text.UTF8Encoding -ArgumentList $false
[System.IO.File]::WriteAllText($envPath, $content, $encoding)
