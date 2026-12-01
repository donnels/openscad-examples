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

cat > sources.adoc <<'_EOF_'
ifndef::book-flag[]
= OpenSCAD source
endif::book-flag[]

_EOF_

# A project directory may contain documentation/assets but no SCAD models.
# nullglob makes an empty directory glob expand to zero entries rather than
# the literal pattern.
shopt -s nullglob

for project_dir in */; do
    [[ -d "$project_dir" ]] || continue

    cd "$project_dir"
    directory="${project_dir%/}"

    cat >>../sources.adoc <<_EOF_
ifdef::backend-pdf[]
<<<
endif::backend-pdf[]

== $directory - Project

_EOF_

    dir_description=""
    if [[ -f description.txt ]]; then
        dir_description="$(sed 's/[[:space:]]*$//' description.txt)"
    fi

    cat >>../index.adoc <<_EOF_

ifdef::backend-pdf[]
<<<
endif::backend-pdf[]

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

        model_id="$(printf '%s' "$directory/$file" | sha256sum)"
        model_id="model-${model_id:0:16}"

        cat >>../index.adoc <<'_EOF_'
ifdef::backend-pdf[]
[%breakable]
endif::backend-pdf[]
_EOF_

        if [[ "$short" == Library-* ]]; then
            cat >>../index.adoc <<_EOF_

[[${model_id}]]
=== ${short#Library-} - Library

ifdef::backend-pdf[]
[%unbreakable]
--
endif::backend-pdf[]

$description

_EOF_
        else
            cat >>../index.adoc <<_EOF_

[[${model_id}]]
=== $short - 3D Object

ifdef::backend-pdf[]
[%unbreakable]
--
endif::backend-pdf[]

$description

.image
image::${directory}/${short}.png[]

_EOF_
        fi

        cat >>../index.adoc <<_EOF_
ifdef::book-flag[]
xref:${model_id}-source[OpenSCAD source]
endif::book-flag[]
ifndef::book-flag[]
link:++./${directory}/${file}++[OpenSCAD source]
endif::book-flag[]

ifdef::backend-pdf[]
--
endif::backend-pdf[]

_EOF_

        cat >>../sources.adoc <<_EOF_
[[${model_id}-source]]
=== $short

ifdef::book-flag[]
xref:${model_id}[Back to model]

[source,openscad]
----
include::./${directory}/${file}[]
----
endif::book-flag[]
ifndef::book-flag[]
link:++./index.adoc#${model_id}++[Back to model] |
link:++./${directory}/${file}++[OpenSCAD source]
endif::book-flag[]

_EOF_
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
