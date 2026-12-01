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

extract_step() {
    awk -v step="$1" '
        $0 == "      - name: " step { selected=1; next }
        selected && /^        run: \|/ { body=1; next }
        body && /^      - / { exit }
        body { sub(/^          /, ""); print }
    ' "$root/.github/workflows/adoc.yml" > "$2"
    [[ -s "$2" ]] || fail "Could not extract workflow step: $1"
    bash -n "$2"
}

mkdir -p "$tmp/repo/openscad/Project with spaces" "$tmp/repo/openscad/Other" \
    "$tmp/repo/openscad/Empty" "$tmp/repo/scripts" "$tmp/repo/docs" "$tmp/bin"
cp "$root/openscad/indexer.sh" "$tmp/repo/openscad/"
cp "$root/scripts/audit-stls.sh" "$tmp/repo/scripts/"
cd "$tmp/repo"
printf 'cube(1);\n' > 'openscad/Project with spaces/housing.scad'
printf 'module helper() {}\n' > 'openscad/Project with spaces/Library-helper.scad'
printf 'cube(2);\n' > 'openscad/Project with spaces/neighbor.scad'
printf 'cube(3);\n' > 'openscad/Project with spaces/hous.scad'
printf 'import("asset.stl");\n' > openscad/Other/consumer.scad
printf 'mesh A\n' > 'openscad/Project with spaces/housing.stl'
cp 'openscad/Project with spaces/housing.stl' 'openscad/Project with spaces/housing-print1.stl'
printf 'different mesh\n' > openscad/Other/housing.stl
printf 'imported asset\n' > openscad/Other/asset.stl
printf 'no source\n' > openscad/Other/unclaimed.stl
printf 'preview\n' > 'openscad/Project with spaces/housing.png'
printf 'preview\n' > 'openscad/Project with spaces/neighbor.png'
printf 'preview\n' > 'openscad/Project with spaces/hous.png'
printf 'preview\n' > openscad/Other/consumer.png

bash openscad/indexer.sh
cp openscad/index.adoc "$tmp/first-index"
(
    before="$PWD"
    . ./openscad/indexer.sh
    [[ "$before" == "$PWD" ]] || fail 'Indexer changed caller directory'
    ! shopt -q nullglob || fail 'Indexer changed caller shell options'
)
cmp openscad/index.adoc "$tmp/first-index"
contains openscad/index.adoc 'ifndef::book-flag[]'
contains openscad/index.adoc ':localdir: ./openscad/'
contains openscad/index.adoc ':localdir: {openscad-parent-localdir}'
contains openscad/index.adoc ':imagesdir: {openscad-parent-imagesdir}'
contains openscad/index.adoc 'image::Project with spaces/housing.png[]'
contains openscad/index.adoc 'link:++./Project with spaces/housing.scad++[OpenSCAD source]'
contains openscad/index.adoc 'include::./Project with spaces/Library-helper.scad[]'
excludes openscad/index.adoc 'Library-helper.png'
contains openscad/index.adoc '== Empty - Project'

bash scripts/audit-stls.sh > docs/stl-audit.adoc
contains docs/stl-audit.adoc 'Duplicate groups: 1'
contains docs/stl-audit.adoc 'compare `housing.stl` across folders'
contains docs/stl-audit.adoc 'housing-print1.stl] -- no matching SCAD source; compare with'
contains docs/stl-audit.adoc 'Unpaired, unreferenced STLs: 3'
contains docs/stl-audit.adoc 'Referenced assets without local SCAD: 1'
excludes docs/stl-audit.adoc 'asset.stl] -- no matching SCAD source'
excludes docs/stl-audit.adoc 'hous.scad'
[[ -f 'openscad/Project with spaces/housing-print1.stl' ]] || fail 'Audit deleted a file'
GITHUB_ACTIONS=true bash scripts/audit-stls.sh > "$tmp/second-audit" 2> "$tmp/annotations"
cmp docs/stl-audit.adoc "$tmp/second-audit"
contains "$tmp/annotations" '::warning file=openscad/Project with spaces/housing-print1.stl'

extract_step 'Build changed OpenSCAD models and affected projects' "$tmp/build.sh"
extract_step 'Validate generated OpenSCAD references' "$tmp/validate.sh"
extract_step 'Update changes in GitHub repository' "$tmp/publish.sh"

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
bash "$tmp/validate.sh"
rm 'openscad/Project with spaces/housing.png'
if bash "$tmp/validate.sh" > "$tmp/validation.log" 2>&1; then
    fail 'Reference validator accepted a missing preview'
fi
contains "$tmp/validation.log" 'Missing generated OpenSCAD reference'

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

: > .force-rebuild
bash "$tmp/build.sh" > "$tmp/build.log"
[[ ! -e .force-rebuild ]] || fail 'Full rebuild marker was not consumed'
contains "$DOCKER_LOG" '/data/consumer.scad'

: > "$DOCKER_LOG"
EVENT_NAME=pull_request PR_BASE_SHA="$BEFORE_SHA" PR_HEAD_SHA="$PUSH_HEAD_SHA" \
    bash "$tmp/build.sh" > "$tmp/build.log"
[[ ! -s "$DOCKER_LOG" ]] || fail 'Unchanged PR rebuilt geometry'

# Exercise the stale-head check without contacting a remote or making a commit.
cat > "$tmp/bin/git" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ "$1" == ls-remote ]]; then
    printf 'newer-head\trefs/heads/main\n'
else
    printf 'Unexpected git operation: %s\n' "$*" >&2
    exit 99
fi
EOF
chmod +x "$tmp/bin/git"
if GITHUB_SHA=old-head bash "$tmp/publish.sh" > "$tmp/publish.log" 2>&1; then
    fail 'Workflow accepted stale generated output'
fi
contains "$tmp/publish.log" 'main changed during generation'
contains "$root/.github/workflows/adoc.yml" "github.ref == 'refs/heads/main' && steps.git-check.outputs.modified"

printf 'PASS: index contexts, STL audit, project rebuilds, moves/deletions, full rebuild, PR selection, stale publication\n'
