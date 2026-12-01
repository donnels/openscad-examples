#!/usr/bin/env bash
# Create an AsciiDoc index of the OpenSCAD projects, models, and previews.
# A subshell preserves the caller's directory and shell options when sourced.

(
set -euo pipefail
export LC_ALL=C
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

cat > index.adoc <<'_EOF_'
ifndef::book-flag[]
= OpenSCAD model catalog
:toc:
:localdir: ./
endif::book-flag[]

ifdef::book-flag[]
:openscad-parent-localdir: {localdir}
:openscad-parent-imagesdir: {imagesdir}
:localdir: ./openscad/
endif::book-flag[]
:imagesdir: {localdir}

_EOF_

# A project directory may contain documentation/assets but no SCAD models.
# nullglob makes an empty directory glob expand to zero entries rather than
# the literal pattern.
shopt -s nullglob

for project_dir in */; do
    [[ -d "$project_dir" ]] || continue

    cd "$project_dir"
    directory="${project_dir%/}"

    dir_description=""
    if [[ -f description.txt ]]; then
        dir_description="$(sed 's/[[:space:]]*$//' description.txt)"
    fi

    cat >>../index.adoc <<_EOF_

== $directory - Project

$dir_description

_EOF_

    # Iterate directly over the glob: unlike "ls *.scad | while read", this
    # handles spaces in filenames and does not fail when a project has no
    # matching SCAD files.
    for file in *.scad; do
        [[ -f "$file" ]] || continue
        short="${file%.scad}"

        description=""
        if [[ -f "${short}.txt" ]]; then
            description="$(sed 's/[[:space:]]*$//' "${short}.txt")"
        fi

        if [[ "$short" == Library-* ]]; then
            cat >>../index.adoc <<_EOF_

=== ${short#Library-} - Library

$description

ifdef::book-flag[]
.Openscad source
----
include::./${directory}/${file}[]
----
endif::book-flag[]
ifndef::book-flag[]
link:++./${directory}/${file}++[OpenSCAD source]
endif::book-flag[]

_EOF_
        else
            cat >>../index.adoc <<_EOF_

=== $short - 3D Object

$description

.image
image::${directory}/${short}.png[]

ifdef::book-flag[]
.Openscad source
----
include::./${directory}/${file}[]
----
endif::book-flag[]
ifndef::book-flag[]
link:++./${directory}/${file}++[OpenSCAD source]
endif::book-flag[]

_EOF_
        fi
    done

    cd ..
done

cat >> index.adoc <<'_EOF_'
ifdef::book-flag[]
:localdir: {openscad-parent-localdir}
:imagesdir: {openscad-parent-imagesdir}
:!openscad-parent-localdir:
:!openscad-parent-imagesdir:
endif::book-flag[]
_EOF_
)
