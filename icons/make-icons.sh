#!/usr/bin/env bash
# icons.hby from icons/tools/*.svg: each icon drawn as a PNG twice its
# size (48 by 48, so it's sharp on a screen with more pixels), in base64,
# so kiln carries its icons in itself and needs no file beside it.
# Run it after changing an icon: icons/make-icons.sh (from the kiln
# folder). It needs rsvg-convert (librsvg).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
command -v rsvg-convert > /dev/null || { echo "make-icons.sh needs rsvg-convert (librsvg)"; exit 1; }
out=icons.hby
{
	echo "// icons.hby — the toolbars' icons, made by icons/make-icons.sh from"
	echo "// icons/tools/*.svg: change those, and run it, not this."
	echo
	echo "// an icon, as a PNG in base64 (\"\" if there's none by that name)"
	echo "str icon_png const str &Name {"
	first=1
	for svg in icons/tools/*.svg; do
		name=$(basename "$svg" .svg)
		data=$(rsvg-convert -w 48 -h 48 "$svg" | base64 | tr -d '\n')
		if [[ $first == 1 ]]; then
			echo "	if Name == \"$name\" {"
			first=0
		else
			echo "	} else if Name == \"$name\" {"
		fi
		echo "		return \"$data\""
	done
	echo "	}"
	echo "	return \"\""
	echo "}"
} > "$out"
echo "$out: $(ls icons/tools/*.svg | wc -l) icons"
