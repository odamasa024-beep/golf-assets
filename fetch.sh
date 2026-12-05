set -e
B=https://dl.polyhaven.org/file/ph-assets
mkdir -p out/tex out/trees raw
curl -sfL $B/HDRIs/hdr/2k/kloppenheim_06_puresky_2k.hdr -o out/sky.hdr
for t in forrest_ground_01 leafy_grass coast_sand_01 aerial_grass_rock grass_path_2 sandy_gravel_02; do
for m in diff nor_gl rough; do
curl -sfL $B/Textures/jpg/2k/$t/"$t"_"$m"_2k.jpg -o out/tex/"$t"_"$m".jpg || echo fail $t $m
convert out/tex/"$t"_"$m".jpg -resize 1024x1024 -quality 82 out/tex/"$t"_"$m".jpg || true
done
done
curl -sfL https://github.com/zeux/meshoptimizer/releases/download/v0.22/gltfpack-ubuntu.zip -o gp.zip
unzip -o gp.zip
chmod +x gltfpack
cat > mk.py <<EOF
import json,urllib.request,sys
i=sys.argv[1]
q=urllib.request.Request("https://api.polyhaven.com/files/"+i,headers={"User-Agent":"Mozilla/5.0"})
g=json.load(urllib.request.urlopen(q))["gltf"]["1k"]["gltf"]
u=[(g["url"],i+".gltf")]+[(v["url"],k) for k,v in g["include"].items()]
open("raw/"+i+"/list.txt","w").write("\n".join(a+" "+b for a,b in u)+"\n")
EOF
for spec in tree_small_02:0.01 pine_sapling_medium:0.004 fir_tree_01:0.004 pine_tree_01:0.002; do
id=$(echo $spec | cut -d: -f1)
R=$(echo $spec | cut -d: -f2)
mkdir -p raw/$id out/trees/$id
python3 mk.py $id
while read url path; do
mkdir -p raw/$id/$(dirname $path)
curl -sfL $url -o raw/$id/$path
done < raw/$id/list.txt
./gltfpack -i raw/$id/$id.gltf -o raw/$id/lod.gltf -si $R -noq
cp raw/$id/lod.gltf raw/$id/lod.bin out/trees/$id/
cp -r raw/$id/textures out/trees/$id/ || true
find out/trees/$id -name "*.jpg" -o -name "*.png" | while read f; do convert "$f" -resize 512x512 "$f" || true; done
done
du -sh out
git config user.name golfbot
git config user.email golfbot@users.noreply.github.com
git add out
git commit -m "assets" || true
git push || true
