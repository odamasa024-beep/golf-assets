set -e
mkdir -p out/meta
for id in tree_small_02 pine_sapling_medium fir_tree_01 pine_tree_01; do
curl -sfL -A Mozilla/5.0 https://api.polyhaven.com/files/$id -o out/meta/$id.json || echo fail $id
curl -sfL -A Mozilla/5.0 https://api.polyhaven.com/info/$id -o out/meta/$id.info.json || true
done
cat > mk.py <<EOF
import json,urllib.request,sys
i=sys.argv[1]
q=urllib.request.Request("https://api.polyhaven.com/files/"+i,headers={"User-Agent":"Mozilla/5.0"})
g=json.load(urllib.request.urlopen(q))["gltf"]["1k"]["gltf"]
req=urllib.request.Request(g["url"],headers={"User-Agent":"Mozilla/5.0"})
open("out/meta/"+i+".raw.gltf","wb").write(urllib.request.urlopen(req).read())
EOF
for id in tree_small_02 pine_sapling_medium fir_tree_01 pine_tree_01; do python3 mk.py $id || true; done
git config user.name golfbot
git config user.email golfbot@users.noreply.github.com
git add out
git commit -m "meta" || true
git push || true
