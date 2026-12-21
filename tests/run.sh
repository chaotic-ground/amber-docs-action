#!/bin/sh
# Runs amber-docs.sh on copies of tests/fixture; needs amber on PATH.
set -eu
cd "$(dirname "$0")/.."
script=$PWD/amber-docs.sh
failures=0

fail() {
    echo "not ok: $1" >&2
    failures=$((failures + 1))
}

fresh() {
    dir=$(mktemp -d)
    cp -R tests/fixture/. "$dir"
    cd "$dir"
}

(fresh; "$script" --check) || fail "the committed fixture is up to date"

(fresh; "$script"; "$script" --check) || fail "a second write changes nothing"

(fresh; sed -i 's/Returns `text` twice./Old text./' README.md; ! "$script" --check 2>/dev/null) ||
    fail "--check fails on a stale README"

(fresh; "$script"; ! grep -q hidden README.md && ! grep -q helper README.md) || fail "private functions are left out"

(fresh; mv README.md DOCS.md; "$script" --check --readme DOCS.md) || fail "--readme picks another file"

(fresh; "$script" --check lib.ab) || fail "an explicit entry works"

(fresh; cp lib.ab other.ab; ! "$script" --check 2>/dev/null) || fail "two entry candidates are refused"

(fresh; printf '# x\n' > README.md; ! "$script" 2>/dev/null) || fail "a README without markers is refused"

if [ "$failures" -ne 0 ]; then
    exit 1
fi
echo "all tests passed"
