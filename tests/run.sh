#!/usr/bin/env bash
# Kiln's tests: each tests/*-test.cby must print exactly its //> lines,
# interpreted or compiled, run in the kiln folder; one with a `// script:`
# line is the editor, in a window, following that script (skipped without
# Cabby's world library). And all of Kiln follows Cabby's STYLE.md.
#
# Usage: tests/run.sh [path/to/cabby] [run|compile]
# (cabby by name, when no path is given)
DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CLI=${1:-cabby}
MODE=${2:-run}
if [[ "$CLI" == */* ]]; then
	CLI=$(cd "$(dirname "$CLI")" && pwd)/$(basename "$CLI")
else
	CLI=$(command -v "$CLI") || { echo "cabby isn't here: give its path"; exit 1; }
fi
[[ -x "$CLI" ]] || { echo "$CLI isn't a program"; exit 1; }
LIBDIR=${CABBY_LIB:-$(dirname "$CLI")/lib}

# timeout SECONDS COMMAND...: GNU's, or Homebrew's gtimeout on a Mac (or,
# with neither, the command run without one)
if ! command -v timeout > /dev/null; then
	if command -v gtimeout > /dev/null; then
		timeout() { gtimeout "$@"; }
	else
		timeout() { shift; "$@"; }
	fi
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
pass=0 fail=0 skipped=0
for f in "$DIR"/tests/*-test.cby; do   # (the rest are what they use: a script)
	name=$(basename "$f" .cby)
	script=$(sed -n 's/^\/\/ script: //p' "$f" | head -1)
	if [[ -n "$script" && ! -f "$LIBDIR/libcabbyworld.so" && ! -f "$LIBDIR/libcabbyworld.dylib" ]]; then
		skipped=$((skipped+1)); continue
	fi
	sed -n 's/^\/\/> \{0,1\}//p' "$f" > "$TMP/want"
	runner=(env CABBY_GUI_SCRIPT="$script" CABBY="$CLI")
	if [[ "$MODE" == compile ]]; then
		if ! (cd "$DIR" && "$CLI" -c "$f" -o "$TMP/$name") > "$TMP/err" 2>&1; then
			fail=$((fail+1)); echo "FAIL $name (compile)"; head -20 "$TMP/err" | sed 's/^/  | /'; continue
		fi
		(cd "$DIR" && timeout 120 "${runner[@]}" "$TMP/$name") > "$TMP/got" 2> "$TMP/err"; rc=$?
	else
		(cd "$DIR" && timeout 120 "${runner[@]}" "$CLI" "$f") > "$TMP/got" 2> "$TMP/err"; rc=$?
	fi
	grep -vE 'libEGL|DRI3|^$' "$TMP/err" > "$TMP/err2"
	if [[ $rc -eq 0 ]] && cmp -s "$TMP/want" "$TMP/got" && [[ ! -s "$TMP/err2" ]]; then
		pass=$((pass+1))
	else
		fail=$((fail+1)); echo "FAIL $name (exit $rc)"
		diff "$TMP/want" "$TMP/got" | head -20 | sed 's/^/  | /'
		head -10 "$TMP/err2" | sed 's/^/  ! /'
	fi
done
if [[ "$MODE" != compile ]]; then
	for f in "$DIR"/kiln.cby "$DIR"/tests/*.cby "$DIR"/examples/*.cby; do   # (with what they use: model and the rest)
		[[ -f "$f" ]] || continue
		if ! (cd "$DIR" && "$CLI" --style "$f") > "$TMP/style" 2>&1; then
			fail=$((fail+1)); echo "FAIL style: $(basename "$f")"; head -10 "$TMP/style" | sed 's/^/  | /'
		fi
	done
fi
echo "kiln ($MODE): $pass passed, $fail failed$([[ $skipped -gt 0 ]] && echo " ($skipped skipped: no world library)")"
[[ $fail -eq 0 ]]
