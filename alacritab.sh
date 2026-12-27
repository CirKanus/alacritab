#!/bin/bash
# Herramienta del proyecto Alacritab: Alacritty oficial + parche de pestanas.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

UPSTREAM=https://github.com/alacritty/alacritty.git
PATCH=$PWD/patches/tabs.patch
. ./VERSION
FULL="${ALACRITTY#v}.$REVISION"

die() { echo "ERROR: $*" >&2; exit 1; }

usage() {
    cat <<EOF
Uso: ./alacritab.sh ORDEN

  preparar          Descarga Alacritty $ALACRITTY en src/ y aplica las pestanas
  guardar           Guarda en patches/tabs.patch los cambios hechos en src/
  probar            Pasa los tests
  compilar          Compila; el resultado queda en build/target/release/alacritab
  appimage          Compila y crea el AppImage en dist/
  rpm               Crea el RPM en dist/ (solo en openSUSE)
  ultima            Muestra la ultima version estable de Alacritty
  actualizar [vX]   Cambia de version de Alacritty (por defecto, a la ultima)
  obs CARPETA       Copia los archivos del paquete a tu carpeta de OBS

Version actual: $FULL
EOF
}

latest() {
    git ls-remote --tags --refs "$UPSTREAM" 'v*' | sed 's|.*refs/tags/||' \
        | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1
}

# $1 = version de destino. La version del parche tambien se descarga porque
# git la necesita para fusionar cuando el codigo oficial ha cambiado.
prepare() {
    local target=$1
    if [ -d src ]; then
        src_saved || die "src/ tiene cambios sin guardar. Usa 'guardar' o borra src/."
    fi
    # src/ solo se sustituye cuando la descarga ha terminado bien
    rm -rf src.new
    git init -q src.new
    git -C src.new remote add origin "$UPSTREAM"
    git -C src.new fetch -q --depth 1 origin "refs/tags/$ALACRITTY:refs/tags/$ALACRITTY" \
        || die "No se pudo descargar $ALACRITTY"
    [ "$target" = "$ALACRITTY" ] \
        || git -C src.new fetch -q --depth 1 origin "refs/tags/$target:refs/tags/$target" \
        || die "No se pudo descargar $target"
    git -C src.new -c advice.detachedHead=false checkout -q "$target" || die "No se pudo extraer $target"
    rm -rf src
    mv src.new src
    git -C src apply --3way --index "$PATCH" || return 1
    [ "$target" != "$ALACRITTY" ] || mark_saved
}

# Sin la cabecera, que se puede editar a mano
patch_sum() { sed -n '/^diff --git /,$p' "$PATCH" | sha256sum; }

# Anota en src/.git que src/ coincide con el parche actual
mark_saved() {
    git -C src write-tree > src/.git/alacritab-tree
    patch_sum > src/.git/alacritab-patch
}

# Comprueba que no hay en src/ cambios que falten en el parche
src_saved() {
    git -C src add -A
    git -C src diff --cached --quiet HEAD -- 2>/dev/null \
        || [ "$(git -C src write-tree)" = "$(cat src/.git/alacritab-tree 2>/dev/null)" ]
}

# Comprueba que src/ corresponde a VERSION y al parche (cambian con 'git pull')
check_src() {
    [ -d src ] || prepare "$ALACRITTY"
    [ "$(git -C src rev-parse HEAD)" = "$(git -C src rev-parse -q --verify "refs/tags/$ALACRITTY^{commit}")" ] \
        || die "src/ no es de Alacritty $ALACRITTY. Copia tus cambios de src/ si los hay, borra src/ y ejecuta 'preparar'."
    [ ! -e src/.git/alacritab-patch ] \
        || [ "$(cat src/.git/alacritab-patch)" = "$(patch_sum)" ] \
        || die "El parche ha cambiado desde que se creo src/. Copia tus cambios de src/ si los hay, borra src/ y ejecuta 'preparar'."
}

src_diff() { git -C src diff --cached --full-index --binary HEAD; }

save() {
    [ -d src ] || die "No existe src/. Ejecuta antes 'preparar'."
    # Un src/ antiguo sobrescribiria un parche mas nuevo
    check_src
    if git -C src grep -nE '^(<<<<<<<|>>>>>>>) ' -- '*.rs' '*.toml' '*.scd'; then
        die "Quedan conflictos sin resolver en esos archivos."
    fi
    git -C src add -A
    ! git -C src diff --cached --quiet HEAD -- || die "src/ no tiene ningun cambio."
    # Conserva la cabecera del parche, que explica los cambios de cada archivo
    { sed '/^diff --git /,$d' "$PATCH"; src_diff; } > "$PATCH.new"
    mv "$PATCH.new" "$PATCH"
    mark_saved
    echo "Guardado en patches/tabs.patch"
}

# Copia src/ a build/ y la renombra; asi src/ solo contiene las pestanas
stage() {
    check_src
    git -C src add -A
    mkdir -p build
    find build -mindepth 1 -maxdepth 1 ! -name target -exec rm -rf {} +
    (cd src && git ls-files -z | tar --null -T - -cf -) | tar -C build -xf -
    (cd build && bash ../rebrand.sh "$FULL" ../assets/alacritab.png)
}

build() { stage; (cd build && cargo build --release --locked); }

appimage() {
    build
    local dir=dist/AppDir arch out tool base=https://github.com/AppImage
    arch=$(uname -m); out=dist/Alacritab-$FULL-$arch.AppImage
    rm -rf "$dir"; mkdir -p "$dir/usr/bin" "$dir/usr/share/licenses/alacritab" tools
    install -m755 packaging/appimage/AppRun "$dir/AppRun"
    install -m755 build/target/release/alacritab "$dir/usr/bin/"
    strip "$dir/usr/bin/alacritab"
    # Sin la FreeType del sistema no se ven los emojis en color
    readelf -d "$dir/usr/bin/alacritab" | grep -q 'libfreetype\.so' \
        || die "FreeType ha quedado incrustada: hace falta freetype2 >= 24.3.18 (pkg-config)."
    cp build/extra/linux/Alacritab.desktop "$dir/"
    cp assets/alacritab.svg "$dir/Alacritab.svg"
    cp assets/alacritab.png "$dir/.DirIcon"
    cp LICENSE-* "$dir/usr/share/licenses/alacritab/"
    tool=tools/appimagetool-$arch
    [ -s "$tool" ] || { curl -fL -o "$tool.tmp" "$base/appimagetool/releases/download/continuous/appimagetool-$arch.AppImage"; mv "$tool.tmp" "$tool"; }
    [ -s "tools/runtime-$arch" ] || { curl -fL -o tools/runtime.tmp "$base/type2-runtime/releases/download/continuous/runtime-$arch"; mv tools/runtime.tmp "tools/runtime-$arch"; }
    chmod +x "$tool"
    ARCH=$arch "$tool" --appimage-extract-and-run --no-appstream \
        --runtime-file "tools/runtime-$arch" "$dir" "$out"
    rm -rf "$dir"
    echo "Creado $out"
}

rpm_package() {
    local top name=alacritab-$FULL
    check_src
    # El RPM se crea con el parche, no con src/
    src_saved || die "src/ tiene cambios sin guardar. Ejecuta antes 'guardar'."
    mkdir -p dist
    top=$(mktemp -d "$PWD/dist/rpmbuild.XXXXXX")
    mkdir -p "$top/SOURCES" "$top/SPECS" "$top/vendor"

    # Mismos archivos que genera OBS: codigo oficial y dependencias de Rust
    git -C src archive --prefix="$name/" HEAD | tar -C "$top/vendor" -xf -
    tar -C "$top/vendor" --zstd -cf "$top/SOURCES/$name.tar.zst" "$name"
    (
        cd "$top/vendor/$name"
        mkdir -p .cargo
        cargo vendor --locked vendor > .cargo/config.toml
        tar --zstd -cf "$top/SOURCES/vendor.tar.zst" vendor .cargo
    )
    cp patches/tabs.patch rebrand.sh assets/alacritab.{svg,png} "$top/SOURCES/"
    sed "s/@VERSION@/$FULL/" packaging/obs/alacritab.spec > "$top/SPECS/alacritab.spec"

    rpmbuild -bb --define "_topdir $top" "$top/SPECS/alacritab.spec"
    cp "$top"/RPMS/*/"$name"-*.rpm dist/
    rm -rf "${top:?}"
    echo "Creado $(ls dist/"$name"-*.rpm)"
}

update() {
    local new=${1:-$(latest)}
    [ -n "$new" ] || die "No se pudo consultar la ultima version."
    [ "$new" != "$ALACRITTY" ] || { echo "Ya estas en $ALACRITTY"; return; }
    echo "Pasando de $ALACRITTY a $new..."
    local ok=1
    prepare "$new" || ok=0
    [ $ok = 1 ] || [ -n "$(git -C src diff --name-only --diff-filter=U)" ] \
        || die "El parche no se puede aplicar a $new."
    sed -i "s/^ALACRITTY=.*/ALACRITTY=$new/; s/^REVISION=.*/REVISION=1/" VERSION
    ALACRITTY=$new
    if [ $ok = 0 ]; then
        echo
        echo "Hay conflictos. Archivos afectados:"
        git -C src diff --name-only --diff-filter=U
        echo "Corrigelos en src/ (busca '<<<<<<<') y ejecuta: ./alacritab.sh guardar"
        return 1
    fi
    save
    echo "Listo. Ahora: ./alacritab.sh probar"
}

obs() {
    local dest=${1:-}
    [ -d "$dest" ] || die "Indica la carpeta del paquete de OBS."
    cp patches/tabs.patch rebrand.sh assets/alacritab.{svg,png} "$dest/"
    sed "s/@TAG@/$ALACRITTY/; s/@VERSION@/$FULL/" packaging/obs/_service > "$dest/_service"
    sed "s/@VERSION@/$FULL/" packaging/obs/alacritab.spec > "$dest/alacritab.spec"
    echo "Copiado a $dest (version $FULL)"
}

case "${1:-}" in
    preparar)   prepare "$ALACRITTY"; echo "Codigo listo en src/" ;;
    guardar)    save ;;
    probar)     stage; (cd build && cargo test --locked) ;;
    compilar)   build ;;
    appimage)   appimage ;;
    rpm)        rpm_package ;;
    ultima)     latest ;;
    actualizar) update "${2:-}" ;;
    obs)        obs "${2:-}" ;;
    *)          usage ;;
esac
