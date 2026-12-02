# Builds web-sized media for the "Selected Work" grid.
# For each video: assets/work/<id>.jpg (poster), <id>-prev.mp4 (6s muted hover loop), <id>.mp4 (web version, max 60s, with audio)
# For each design: assets/work/<id>.jpg (grid crop) and <id>-full.jpg (lightbox)
# Re-run safely: existing outputs are skipped.
$A = "D:\Ab portfolio\Animation"
$D = "D:\Ab portfolio\Design"
$out = Join-Path $PSScriptRoot "..\assets\work"
New-Item -ItemType Directory -Force $out | Out-Null

$videos = [ordered]@{
  "flcr-03"        = "$A\FLCR Shoot Reels 03 (Mar) V1.mp4"
  "flcr-07"        = "$A\FLCR Shoot Reels 07 (Feb).mp4"
  "bfly-shoot-08"  = "$A\Butterfly\Butterfly March Shoot Reels 08 V1.mp4"
  "bfly-shoot-09"  = "$A\Butterfly\Butterfly March Shoot Reels 09 V7.mp4"
  "frochi-shoot-01"= "$A\Frochi\Frochi shoot Reel 01.mp4"
  "frochi-shoot-03"= "$A\Frochi\Frochi shoot Reel 03.mp4"
  "mirha"          = "$A\Mirha Homes Brand Video Post 02 V4.mp4"
  "newbury"        = "$A\Newbury Director Video - March V7.mp4"
  "anim-04"        = "$A\Animation 04 V1.mp4"
  "anim-05"        = "$A\Animation 05.mp4"
  "tcomp"          = "$A\2d Animation\TCOMP-Promotion-Reel.mp4"
  "reel-08"        = "$A\2d Animation\Reel 08.mp4"
  "snapchat"       = "$A\2d Animation\SnapChat-Animation.mp4"
  "appmysite"      = "$A\2d Animation\App-My-Site-Animation.mp4"
  "regent-intro"   = "$A\AI Videos\Regent Developments AI Videos Model Intro.mp4"
  "regent-02"      = "$A\AI Videos\Regent Developments AI Videos 02.mp4"
  "waterside"      = "$A\AI Videos\241 Waterside 6th teaser V4.mp4"
  "ai-reel-4"      = "$A\AI Videos\Reel 4 Final.mp4"
  "ssl-01"         = "$A\AI Videos\SSL April Research Videos 01 V1.mp4"
  "ai-post-4"      = "$A\AI Videos\Post 4 - Animation V3.mp4"
  "frochi-straw"   = "$A\Frochi\Post 10 - 3D Product Strawberry (GIF).mp4"
  "frochi-choc"    = "$A\Frochi\Post 12 - 3D Product (Chocolate).mp4"
  "frochi-gut"     = "$A\Frochi\Post 6 - Reel (Boost Your Gut Health) (Lifestyle & Product).mp4"
  "bfly-campaign"  = "$A\Butterfly\Post 11 - Campaign Reel.mp4"
  "bfly-14"        = "$A\Butterfly\Post 14 - Reel.mp4"
  "bfly-01"        = "$A\Butterfly\Post 1 (Reel).mp4"
}

$designs = [ordered]@{
  "d-axon-xmas"    = "$D\Axon\Axon-Christmas-v2.jpg"
  "d-axon-7"       = "$D\Axon\Post-7---Static-v2.jpg"
  "d-bfly-school"  = "$D\Butterfly\Besties-Back-to-School.jpg"
  "d-bfly-9"       = "$D\Butterfly\Post-9-v2.jpg"
  "d-desi-11"      = "$D\Desi Downtown\Post-11.jpg"
  "d-desi-5"       = "$D\Desi Downtown\Post-5---Static.jpg"
  "d-frochi-open"  = "$D\Frochi\Now-Open---Static.jpg"
  "d-frochi-13"    = "$D\Frochi\Post-13---Static.jpg"
  "d-re-avelon"    = "$D\Real Estate\Avelon-Grid-7-copy.jpg"
  "d-re-15"        = "$D\Real Estate\Post-15.jpg"
  "d-poster"       = "$D\Proposal Design Brand Overview\Digital-Poster-Advertising-Mockup-03.jpg"
  "d-screen"       = "$D\Proposal Design Brand Overview\Digital-Screen-Advertising-Mockup-03.jpg"
}

$crop = "scale=480:600:force_original_aspect_ratio=increase,crop=480:600"
foreach ($id in $videos.Keys) {
  $src = $videos[$id]
  if (-not (Test-Path $src)) { Write-Warning "missing $src"; continue }
  if (-not (Test-Path "$out\$id.jpg"))      { & ffmpeg -v error -y -ss 2 -i $src -frames:v 1 -vf $crop -q:v 4 "$out\$id.jpg" }
  if (-not (Test-Path "$out\$id-prev.mp4")) { & ffmpeg -v error -y -ss 1 -t 6 -i $src -an -vf "$crop,fps=30" -c:v libx264 -crf 28 -preset medium -pix_fmt yuv420p -movflags +faststart "$out\$id-prev.mp4" }
  if (-not (Test-Path "$out\$id.mp4"))      { & ffmpeg -v error -y -t 60 -i $src -vf "scale='if(gt(iw,ih),min(1280,iw),-2)':'if(gt(iw,ih),-2,min(1280,ih))'" -c:v libx264 -crf 26 -preset veryfast -pix_fmt yuv420p -c:a aac -b:a 112k -movflags +faststart "$out\$id.mp4" }
  "done $id"
}
foreach ($id in $designs.Keys) {
  $src = $designs[$id]
  if (-not (Test-Path $src)) { Write-Warning "missing $src"; continue }
  & ffmpeg -v error -y -i $src -vf $crop -q:v 4 "$out\$id.jpg"
  & ffmpeg -v error -y -i $src -vf "scale='min(1400,iw)':-2" -q:v 3 "$out\$id-full.jpg"
  "done $id"
}
"ALL DONE"
