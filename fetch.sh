set -e
H=https://dl.polyhaven.org/file/ph-assets/HDRIs/hdr/2k
mkdir -p out/sky
for s in kloofendal_48d_partly_cloudy_puresky qwantani_noon_puresky kloofendal_43d_clear_puresky; do
curl -sfL $H/"$s"_2k.hdr -o out/sky/"$s".hdr || echo fail $s
done
git config user.name golfbot
git config user.email golfbot@users.noreply.github.com
git add out
git commit -m "sky" || true
git push || true
