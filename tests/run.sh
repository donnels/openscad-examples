#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

contains() {
    grep -qF -- "$2" "$1" || fail "$1 does not contain: $2"
}

excludes() {
    if grep -qF -- "$2" "$1"; then
        fail "$1 unexpectedly contains: $2"
    fi
}

awk '
    $0 == "      - name: Build changed OpenSCAD models and affected projects" { selected=1; next }
    selected && /^        run: \|/ { body=1; next }
    body && /^      - / { exit }
    body { sub(/^          /, ""); print }
' "$root/.github/workflows/adoc.yml" > "$tmp/build.sh"
[[ -s "$tmp/build.sh" ]] || fail 'Build step not found'
bash -n "$tmp/build.sh"

mkdir -p "$tmp/repo/openscad/Project with spaces" "$tmp/repo/openscad/Other" \
    "$tmp/bin"
cp "$root/openscad/indexer.sh" "$tmp/repo/openscad/"
cd "$tmp/repo"
printf 'cube(1);\n' > 'openscad/Project with spaces/housing.scad'
printf 'module helper() {}\n' > 'openscad/Project with spaces/Library-helper.scad'
printf 'cube(2);\n' > 'openscad/Project with spaces/neighbor.scad'
printf 'cube(3);\n' > openscad/Other/consumer.scad
printf 'mesh A\n' > 'openscad/Project with spaces/housing.stl'
cp 'openscad/Project with spaces/housing.stl' 'openscad/Project with spaces/housing-print1.stl'
printf 'preview\n' > 'openscad/Project with spaces/housing.png'

# Geometry is mocked; selection and deletion use real Git commits and files.
cat > "$tmp/bin/docker" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$*" >> "$DOCKER_LOG"
EOF
chmod +x "$tmp/bin/docker"
export PATH="$tmp/bin:$PATH" DOCKER_LOG="$tmp/docker.log"
export container_openscad=fixture-openscad EVENT_NAME=push
export PR_BASE_SHA= PR_HEAD_SHA=
git init -q
git config user.name 'Fixture'
git config user.email 'fixture@example.invalid'
git add .
git commit -qm initial
export BEFORE_SHA
BEFORE_SHA="$(git rev-parse HEAD)"
printf '// changed library\n' >> 'openscad/Project with spaces/Library-helper.scad'
git add .
git commit -qm 'change library'
export PUSH_HEAD_SHA
PUSH_HEAD_SHA="$(git rev-parse HEAD)"
bash "$tmp/build.sh" > "$tmp/build.log"
contains "$DOCKER_LOG" '/data/housing.scad'
contains "$DOCKER_LOG" '/data/neighbor.scad'
excludes "$DOCKER_LOG" '/data/Library-helper.scad'
excludes "$DOCKER_LOG" '/data/consumer.scad'
[[ "$(grep -c '/data/housing.scad' "$DOCKER_LOG")" == 2 ]] || fail 'Model built more than once'

BEFORE_SHA="$PUSH_HEAD_SHA"
mkdir -p openscad/Moved
git mv 'openscad/Project with spaces/housing.scad' openscad/Moved/
git rm -q 'openscad/Project with spaces/neighbor.scad'
git add .
git commit -qm 'move source and delete neighbor'
PUSH_HEAD_SHA="$(git rev-parse HEAD)"
: > "$DOCKER_LOG"
bash "$tmp/build.sh" > "$tmp/build.log"
[[ ! -e 'openscad/Project with spaces/housing.stl' ]] || fail 'Old generated output survived source move'
[[ ! -e 'openscad/Project with spaces/housing.png' ]] || fail 'Old preview survived source move'
[[ -f 'openscad/Project with spaces/housing-print1.stl' ]] || fail 'Print variant was removed'
contains "$DOCKER_LOG" '/data/housing.scad'
excludes "$DOCKER_LOG" '/data/neighbor.scad'

# A removed project must never be recreated by expanding old diff paths.
BEFORE_SHA="$PUSH_HEAD_SHA"
git rm -qr openscad/Moved
git commit -qm 'remove moved project'
PUSH_HEAD_SHA="$(git rev-parse HEAD)"
bash "$tmp/build.sh" > "$tmp/build.log"
[[ ! -d openscad/Moved ]] || fail 'Workflow recreated a removed project'
contains "$tmp/build.log" 'Skipping removed project directory: Moved'

: > "$DOCKER_LOG"
BEFORE_SHA="$PUSH_HEAD_SHA"
bash "$tmp/build.sh" > "$tmp/build.log"
[[ ! -s "$DOCKER_LOG" ]] || fail 'Unchanged tree rebuilt geometry'

printf 'PASS: rebuild selection, moves/deletions, unchanged projects\n'
