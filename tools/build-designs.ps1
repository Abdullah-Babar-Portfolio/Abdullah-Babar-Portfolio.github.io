# Builds the Graphic Design gallery from D:\Ab portfolio\Design.
# Each sub-folder becomes a brand tab. Outputs:
#   assets/design/<brand>/<n>.jpg       (600px-wide thumbnail, original aspect)
#   assets/design/<brand>/<n>-full.jpg  (max 1600px, for the lightbox)
#   assets/design/designs.js            (manifest the page reads)
# Exact duplicate files (same size in the same folder) are skipped.
$src = "D:\Ab portfolio\Design"
$out = Join-Path $PSScriptRoot "..\assets\design"
New-Item -ItemType Directory -Force $out | Out-Null

function Slug($s) { ($s.ToLower() -replace '[^a-z0-9]+', '-').Trim('-') }

$brands = @()
foreach ($dir in Get-ChildItem $src -Directory | Sort-Object Name) {
  $slug = Slug $dir.Name
  New-Item -ItemType Directory -Force "$out\$slug" | Out-Null
  $seen = @{}
  $items = @()
  $n = 0
  foreach ($f in Get-ChildItem $dir.FullName -File | Where-Object { $_.Extension -match '^\.(jpe?g|png|webp)$' } | Sort-Object Name) {
    $base = [IO.Path]::GetFileNameWithoutExtension($f.Name) -replace '\.jpg$', ''
    $key = "$($f.Length)"
    if ($seen.ContainsKey($key) -or $seen.ContainsKey("name:$base")) { continue }
    $seen[$key] = 1; $seen["name:$base"] = 1
    $n++
    $id = "{0:D2}" -f $n
    $thumb = "$out\$slug\$id.jpg"; $full = "$out\$slug\$id-full.jpg"
    if (-not (Test-Path $thumb)) { & ffmpeg -v error -y -i $f.FullName -vf "scale='min(600,iw)':-2" -q:v 4 $thumb }
    if (-not (Test-Path $full))  { & ffmpeg -v error -y -i $f.FullName -vf "scale='min(1600,iw)':-2" -q:v 3 $full }
    $wh = (& ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0:s=x $thumb) -split 'x'
    $items += "{f:'$id',w:$($wh[0]),h:$($wh[1])}"
  }
  $name = $dir.Name -replace 'Proposal Design Brand Overview', 'Brand Mockups'
  $brands += "{name:'$name',slug:'$slug',items:[$($items -join ',')]}"
  "done $($dir.Name): $n images"
}
"window.DESIGNS=[`n$($brands -join ",`n")`n];" | Out-File -Encoding utf8 "$out\designs.js"
"ALL DONE"
