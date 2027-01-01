# fix-image-paths.ps1
# Sua duong dan anh tuyen doi -> tuong doi trong file .md

$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$files = Get-ChildItem -Path $root -Recurse -Filter *.md -File |
    Where-Object { $_.FullName -notmatch '\\(\.git|node_modules|\.venv|venv)\\' }

Write-Host "Tim thay $($files.Count) file .md"
$total = 0

$mdRegex = [regex]'(!\[[^\]]*\]\()(/[^)\s]+)(\))'
$htmlRegex = [regex]'(<img[^>]*\ssrc=")(/[^"\s]+)(")'

foreach ($f in $files) {
    $text = Get-Content -Raw -Encoding UTF8 $f.FullName
    $orig = $text
    $dir = $f.DirectoryName

    $text = $mdRegex.Replace($text, {
        param($m)
        $alt = $m.Groups[1].Value
        $p   = $m.Groups[2].Value
        $close = $m.Groups[3].Value
        $target = Join-Path $root $p.TrimStart('/')
        $rel = [System.IO.Path]::GetRelativePath($dir, $target) -replace '\\','/'
        if ($rel -ne $p) {
            Write-Host "  $($f.Name): $p -> $rel"
            $script:total++
        }
        return $alt + $rel + $close
    })

    $text = $htmlRegex.Replace($text, {
        param($m)
        $pre  = $m.Groups[1].Value
        $p    = $m.Groups[2].Value
        $post = $m.Groups[3].Value
        $target = Join-Path $root $p.TrimStart('/')
        $rel = [System.IO.Path]::GetRelativePath($dir, $target) -replace '\\','/'
        if ($rel -ne $p) {
            Write-Host "  $($f.Name): $p -> $rel"
            $script:total++
        }
        return $pre + $rel + $post
    })

    if ($text -ne $orig) {
        [System.IO.File]::WriteAllText($f.FullName, $text, [System.Text.UTF8Encoding]::new($false))
    }
}

Write-Host "Tong cong: $total thay doi"