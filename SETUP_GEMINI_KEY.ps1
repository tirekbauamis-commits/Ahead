$ErrorActionPreference = 'Stop'

$appDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$envFile = Join-Path $appDir 'backend\.env'
$exampleFile = Join-Path $appDir 'backend\.env.example'

if (-not (Test-Path -LiteralPath $envFile)) {
    Copy-Item -LiteralPath $exampleFile -Destination $envFile
}

$lines = [System.Collections.Generic.List[string]]::new()
Get-Content -LiteralPath $envFile | ForEach-Object { $lines.Add($_) }
$keyLine = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^\s*GEMINI_API_KEY\s*=') {
        $keyLine = $i
        break
    }
}

if ($keyLine -ge 0 -and $lines[$keyLine] -match '^\s*GEMINI_API_KEY\s*=\s*\S+') {
    $replace = Read-Host 'Key Gemini sudah tersimpan. Ganti dengan key baru? (y/n)'
    if ($replace -notin @('y', 'Y')) {
        Write-Host 'Konfigurasi tidak diubah.' -ForegroundColor Yellow
        exit 0
    }
}

$secureKey = Read-Host 'Masukkan Gemini API key dari Google AI Studio (input tersembunyi)' -AsSecureString
if ($secureKey.Length -eq 0) {
    Write-Host 'Key kosong. Konfigurasi tidak diubah.' -ForegroundColor Yellow
    exit 1
}

$pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
try {
    $plainKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
    $newLine = 'GEMINI_API_KEY=' + $plainKey
    if ($keyLine -ge 0) {
        $lines[$keyLine] = $newLine
    } else {
        $lines.Add($newLine)
    }
    [System.IO.File]::WriteAllLines($envFile, $lines, [System.Text.UTF8Encoding]::new($false))
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
    Remove-Variable plainKey -ErrorAction SilentlyContinue
}

Write-Host 'Key tersimpan di backend/.env. File ini tidak diunggah ke Git.' -ForegroundColor Green
Write-Host 'Jalankan JALANKAN_AHEAD.bat untuk memakai AHEAD AI.' -ForegroundColor Cyan
