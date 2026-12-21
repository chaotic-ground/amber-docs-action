#!/bin/sh
# Writes an Amber file's public functions, from `amber docs`, between a README's api markers.
set -eu

usage='usage: amber-docs.sh [--check] [--readme FILE] [ENTRY]'
check=false
readme=README.md
while [ "$#" -gt 0 ]; do
    case $1 in
        --check) check=true ;;
        --readme)
            [ "$#" -ge 2 ] || { echo "$usage" >&2; exit 2; }
            readme=$2
            shift
            ;;
        -h | --help) echo "$usage"; exit 0 ;;
        --) shift; break ;;
        -*) echo "$usage" >&2; exit 2 ;;
        *) break ;;
    esac
    shift
done

# Without an ENTRY, the entry file is the one .ab file in the current directory.
if [ "$#" -eq 0 ]; then
    set -- *.ab
    if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
        echo "amber-docs: expected one .ab file in $(pwd), found: $*" >&2
        exit 2
    fi
elif [ "$#" -gt 1 ]; then
    echo "$usage" >&2
    exit 2
fi
entry=$1

start='<!-- api start -->'
end='<!-- api end -->'
if ! grep -qxF "$start" "$readme" || ! grep -qxF "$end" "$readme"; then
    echo "amber-docs: $readme needs a line '$start' and a line '$end'" >&2
    exit 2
fi

api=$(mktemp)
out=$(mktemp)
trap 'rm -f "$api" "$out"' EXIT

# amber docs lists private functions too, so keep the sections whose signature starts with pub.
amber docs "$entry" - | awk '
    function flush() { if (keep) printf "%s", section; section = ""; keep = 0 }
    /^## / { flush(); sub(/^## /, "### ") }
    signature { keep = /^pub fun /; signature = 0 }
    /^```ab$/ { signature = 1 }
    { sub(/[ \t]+$/, ""); section = section $0 "\n" }
    END { flush() }
' | awk 'NF { for (; blank > 0; blank--) print ""; print; next } { blank++ }' > "$api"

awk -v api="$api" -v start="$start" -v end="$end" '
    $0 == end { skip = 0 }
    !skip { print }
    $0 == start {
        print ""
        while ((getline line < api) > 0) print line
        print ""
        skip = 1
    }
' "$readme" > "$out"

if [ "$check" = true ]; then
    if ! cmp -s "$readme" "$out"; then
        echo "amber-docs: the API section of $readme is out of date. Run amber-docs.sh to update it." >&2
        diff -u "$readme" "$out" >&2 || true
        exit 1
    fi
else
    cat "$out" > "$readme"
fi
