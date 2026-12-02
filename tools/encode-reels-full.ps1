# Full-length web versions (max 60s, with audio) of the 12 hero-ring clips, for the click-to-watch viewer.
# Order must match the ring: reel01 = first file, etc. Existing outputs are skipped.
$src = "D:\Ab portfolio\Animation"
$out = Join-Path $PSScriptRoot "..\assets\reels"
$picks = @("01.mp4","07.mp4","08.mp4","10.mp4","11.mp4","12.mp4","15.mp4","19.mp4","21.mp4","23.mp4","Animation 04 V1.mp4","FLCR Shoot Reels 03 (Mar) V1.mp4")
$i = 1
foreach ($p in $picks) {
  $n = "{0:D2}" -f $i; $i++
  $dst = "$out\reel$n-full.mp4"
  if (Test-Path $dst) { continue }
  & ffmpeg -v error -y -t 60 -i "$src\$p" -vf "scale='if(gt(iw,ih),min(1280,iw),-2)':'if(gt(iw,ih),-2,min(1280,ih))'" -c:v libx264 -crf 26 -preset veryfast -pix_fmt yuv420p -c:a aac -b:a 112k -movflags +faststart $dst
  "done reel$n"
}
"ALL DONE"
