set -e
M=https://dl.polyhaven.org/file/ph-assets/Models/jpg/1k
for s in tree_small_02:leaves pine_sapling_medium:twig fir_tree_01:twig pine_tree_01:twig; do
id=$(echo $s | cut -d: -f1)
k=$(echo $s | cut -d: -f2)
mkdir -p out/trees/$id/textures
curl -sfL $M/$id/"$id"_"$k"_alpha_1k.jpg -o out/trees/$id/textures/alpha.jpg || echo fail $id
done
git config user.name golfbot
git config user.email golfbot@users.noreply.github.com
git add out
git commit -m "alpha" || true
git push || true
