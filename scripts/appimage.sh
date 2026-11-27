
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)/../"
APPDIR="$ROOT/BinaryBSTide.AppDir"
BINARY="$ROOT/bstide"
LIBDIR="$APPDIR/usr/lib"

if [[ ! -f "$BINARY" ]]; then
    echo "ERROR: bstide executable not found"
    exit 1
fi

rm -rf "$APPDIR"

mkdir -p "$APPDIR/usr/bin" "$LIBDIR"

cp "$BINARY" "$APPDIR/usr/bin/bstide"

# Libraries that must remain provided by the host OS.
is_system_lib() {
    case "$(basename "$1")" in
        libc.so.*|libm.so.*|libdl.so.*|libpthread.so.*|\
        librt.so.*|libresolv.so.*|libnss_*.so.*|\
        ld-linux*.so.*)
            return 0
            ;;
    esac
    return 1
}

declare -A SEEN
QUEUE=(
    "$APPDIR/usr/bin/bstide"
    "/home/zeb/projects/dag-viewer/target/release/libdag_viewer.so"
)

# Also explicitly include Raylib.
QUEUE+=("/usr/local/lib/libraylib.so.600")

while ((${#QUEUE[@]})); do
    FILE="${QUEUE[0]}"
    QUEUE=("${QUEUE[@]:1}")

    [[ -f "$FILE" ]] || continue

    while IFS= read -r DEP; do
        [[ -f "$DEP" ]] || continue

        NAME="$(basename "$DEP")"

        is_system_lib "$NAME" && continue

        [[ -n "${SEEN[$NAME]:-}" ]] && continue
        SEEN[$NAME]=1

        echo "Bundling: $NAME"

        cp -L "$DEP" "$LIBDIR/$NAME"

        QUEUE+=("$LIBDIR/$NAME")
    done < <(
        ldd "$FILE" 2>/dev/null |
        awk '/=> \// {print $3} /^\// {print $1}'
    )
done

# Bundle the DAG viewer library.
cp -L \
    /home/zeb/projects/dag-viewer/target/release/libdag_viewer.so \
    "$LIBDIR/"

# Include Graphviz plugins if installed.
for DIR in /usr/lib64/graphviz /usr/lib/graphviz; do
    if [[ -d "$DIR" ]]; then
        mkdir -p "$APPDIR/usr/lib/graphviz"
        cp -a "$DIR/." "$APPDIR/usr/lib/graphviz/"
    fi
done

# Launcher.
cat > "$APPDIR/AppRun" <<'EOF'
#!/bin/bash
HERE="$(dirname "$(readlink -f "$0")")"

export LD_LIBRARY_PATH="$HERE/usr/lib:$HERE/usr/lib/graphviz${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

if [[ -d "$HERE/usr/lib/graphviz" ]]; then
    export GVBINDIR="$HERE/usr/lib/graphviz"
fi

exec "$HERE/usr/bin/bstide" "$@"
EOF

chmod +x "$APPDIR/AppRun"

# Desktop entry.
cat > "$APPDIR/bstide.desktop" <<'EOF'
[Desktop Entry]
Name=Binary BSTide
Comment=Binary DAG Viewer
Exec=bstide
Icon=bstide
Type=Application
Terminal=false
Categories=Development;Utility;
EOF

# Placeholder icon.
if [[ -f "$ROOT/bstide.png" ]]; then
    cp "$ROOT/bstide.png" "$APPDIR/bstide.png"
else
    echo "WARNING: Add bstide.png for the application icon"
fi

echo
echo "AppDir created: $APPDIR"
echo "Review dependencies and test before distributing."
