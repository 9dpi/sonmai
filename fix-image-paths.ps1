# fix-image-paths.ps1
# Sua duong dan anh tuyen doi -> tuong doi trong file .md va .html
# Ho tro: -DryRun (chi in, khong sua)

param([switch]$DryRun)

$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path

# Quet ca .md va .html
$files = Get-ChildItem -Path $root -Recurse -Include *.md, *.html -File |
    Where-Object { $_.FullName -notmatch '\\(\.git|node_modules|\.venv|venv)\\' }

Write-Host "Tim thay $($files.Count) file (.md + .html)"
if ($DryRun) { Write-Host "[CHE DO XEM THU - KHONG SUA FILE]" }
$total = 0
$fixedFiles = 0

# Regex bat duong dan bat dau bang / trong Markdown va HTML
$mdRegex   = [regex]'(!\[[^\]]*\]\()(/[^)\s]+)(\))'
$htmlRegex = [regex]'(<img[^>]*\ssrc=")(/[^"\s]+)(")'
$linkRegex = [regex]'(<a[^>]*\shref=")(/[^"\s]+)(")'

foreach ($f in $files) {
    $text = Get-Content -Raw -Encoding UTF8 $f.FullName
    $orig = $text
    $dir  = $f.DirectoryName
    $fileChanged = $false

    # Helper: tinh duong dan tuong doi
    function Get-RelPath($absPath) {
        $target = Join-Path $root $absPath.TrimStart('/')
        $rel = [System.IO.Path]::GetRelativePath($dir, $target) -replace '\\','/'
        return $rel
    }

    # Markdown ![alt](/path)
    $text = $mdRegex.Replace($text, {
        param($m)
        $alt = $m.Groups[1].Value
        $p   = $m.Groups[2].Value
        $close = $m.Groups[3].Value
        $rel = Get-RelPath $p
        if ($rel -ne $p) {
            Write-Host "  $($f.Name): $p -> $rel"
            $script:total++
            $script:fileChanged = $true
        }
        return $alt + $rel + $close
    })

    # HTML <img src="/path">
    $text = $htmlRegex.Replace($text, {
        param($m)
        $pre  = $m.Groups[1].Value
        $p    = $m.Groups[2].Value
        $post = $m.Groups[3].Value
        $rel = Get-RelPath $p
        if ($rel -ne $p) {
            Write-Host "  $($f.Name): $p -> $rel"
            $script:total++
            $script:fileChanged = $true
        }
        return $pre + $rel + $post
    })

    # HTML <a href="/path"> (chi sua link noi bo, bo qua http://)
    $text = $linkRegex.Replace($text, {
        param($m)
        $pre  = $m.Groups[1].Value
        $p    = $m.Groups[2].Value
        $post = $m.Groups[3].Value
        # Bo qua neu la URL ngoai hoac anchor
        if ($p -match '^//' -or $p -match '^http') { return $m.Value }
        $rel = Get-RelPath $p
        if ($rel -ne $p) {
            Write-Host "  $($f.Name): $p -> $rel"
            $script:total++
            $script:fileChanged = $true
        }
        return $pre + $rel + $post
    })

    if ($text -ne $orig) {
        $fixedFiles++
        if (-not $DryRun) {
            [System.IO.File]::WriteAllText($f.FullName, $text, [System.Text.UTF8Encoding]::new($false))
        }
    }
}

Write-Host ""
Write-Host "Tong cong: $total thay doi trong $fixedFiles file"
if ($DryRun) {
    Write-Host "[XEM THU] Chua sua file nao. Chay lai khong co -DryRun de sua that."
} else {
    Write-Host "[OK] Da sua xong"
}