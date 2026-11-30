#!/usr/bin/env bash
# Create an AsciiDoc index of the OpenSCAD projects, models, and previews.
# This script is sourced by the GitHub Actions build, so do not change the
# caller's working directory when it finishes.

set -euo pipefail

rm -f index.adoc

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
        dir_description="$(cat description.txt)"
    fi

    cat >>../index.adoc <<_EOF_

=== $directory - Project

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
            description="$(cat "${short}.txt")"
        fi

        if [[ "$short" == Library-* ]]; then
            cat >>../index.adoc <<_EOF_

==== ${short#Library-} - Library

$description

.Openscad source
----
include::./openscad/${directory}/${file}[]
----

_EOF_
        else
            cat >>../index.adoc <<_EOF_

==== $short - 3D Object

$description

.image
image::./openscad/${directory}/${short}.png[]

.Openscad source
----
include::./openscad/${directory}/${file}[]
----

_EOF_
        fi
    done

    cd ..
done
