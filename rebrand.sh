#!/bin/bash
# Convierte el codigo de Alacritty (con las pestanas) en "alacritab" para que pueda
# convivir con el Alacritty original. Ejecutar en la raiz del codigo, indicando
# la version de Alacritab y su icono: rebrand.sh VERSION ICONO.png
#
# Se mantienen a proposito:
#  - los nombres de los crates internos (Cargo.lock no cambia)
#  - TERM=alacritty y las variables ALACRITTY_WINDOW_ID / ALACRITTY_LOG
set -euo pipefail

version=${1:-}
icon=${2:-}
[[ $version =~ ^[0-9]+(\.[0-9]+)+$ ]] || { echo "Uso: rebrand.sh VERSION ICONO.png" >&2; exit 1; }
[ -f "$icon" ] || { echo "No existe el icono: $icon" >&2; exit 1; }
[ -f alacritty/Cargo.toml ] || { echo "Ejecutalo en la raiz del codigo" >&2; exit 1; }
if grep -q '^name = "alacritab"' alacritty/Cargo.toml; then
    echo "Ya estaba renombrado"; exit 0
fi

# 1. Nombre del ejecutable
cat >> alacritty/Cargo.toml <<'EOF'

[[bin]]
name = "alacritab"
path = "src/main.rs"
EOF

# 2. Configuracion, app_id, socket, registros y ayuda
src=alacritty/src
perl -pi -e '
    next if m{https?://};
    s/(?<![A-Za-z])alacritty(?![A-Za-z_]|-theme)/alacritab/g;
    s/\bAlacritty\b/Alacritab/g;
    s/ALACRITTY_SOCKET/ALACRITAB_SOCKET/g;
' $src/cli.rs $src/main.rs $src/panic.rs $src/logging.rs \
  $src/config/mod.rs $src/config/window.rs $src/polling/ipc.rs
perl -pi -e 's/#\[clap\(author, about,/#[clap(name = "alacritab", author, about,/' $src/cli.rs

# Version propia en "alacritab --version"
perl -pi -e "s/env!\(\"CARGO_PKG_VERSION\"\)/\"$version\"/" alacritty/build.rs

# Icono de la ventana en X11
cp "$icon" extra/logo/compat/alacritty-term.png

# 3. Autocompletado y entrada de menu
mv extra/completions/alacritty.bash extra/completions/alacritab.bash
mv extra/completions/alacritty.fish extra/completions/alacritab.fish
mv extra/completions/_alacritty     extra/completions/_alacritab
mv extra/linux/Alacritty.desktop    extra/linux/Alacritab.desktop
perl -pi -e 's/alacritty/alacritab/g; s/Alacritty/Alacritab/g' \
    extra/completions/alacritab.bash extra/completions/alacritab.fish \
    extra/completions/_alacritab extra/linux/Alacritab.desktop

# 4. Paginas de manual
for f in extra/man/alacritty*.scd; do
    perl -pi -e '
        s{Found a bug\? Please report it at _https://github\.com/alacritty/alacritty/issues_\.}{Alacritab is an unofficial project. Please do not report its bugs to Alacritty.}; next if /unofficial project/;
        s/(?<![A-Za-z])alacritty(?![A-Za-z]|-theme|-tabs)/alacritab/g;
        s/(?<![A-Za-z])Alacritty(?![A-Za-z])/Alacritab/g;
        s/\bALACRITTY\b/ALACRITAB/g;
    ' "$f"
    mv "$f" "${f/alacritty/alacritab}"
done

# Si algun cambio futuro del original rompe el renombrado, avisar ya
check() { grep -q -- "$1" "$2" || { echo "Renombrado incompleto: '$1' en $2" >&2; exit 1; }; }
check "String::from(\"$version\")"  alacritty/build.rs
check 'name = "alacritab"'         $src/cli.rs
check 'with_prefix("alacritab")'   $src/config/mod.rs
check 'with_prefix("alacritab")'   $src/polling/ipc.rs
check 'compat/alacritty-term.png' $src/display/window.rs
check '"ALACRITAB_SOCKET"'         $src/polling/ipc.rs
check 'DEFAULT_NAME: &str = "Alacritab"' $src/config/window.rs
check '^    "alacritab",'          $src/logging.rs
check '^Exec=alacritab'            extra/linux/Alacritab.desktop
echo "Renombrado a alacritab"
