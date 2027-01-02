#!/bin/sh
set -eu

XXHSUM=${XXHSUM:-"$(pwd)/xxhsum"}
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT HUP INT TERM
cd "$test_dir"
printf 'numeric limits\n' > input

# The largest representable seed values must be accepted.
"$XXHSUM" --seed 18446744073709551615 input > /dev/null
"$XXHSUM" --seed 18446744073709551610 input > /dev/null
"$XXHSUM" -s18446744073709551615 input > /dev/null

# One past the maximum must still be rejected as too large.
if "$XXHSUM" --seed 18446744073709551616 input > /dev/null 2>&1; then
    echo 'Accepted a seed larger than UINT64_MAX' >&2
    exit 1
fi

# Trailing garbage after a long-option seed must not be silently ignored.
for seed in 123abc 0x10; do
    if "$XXHSUM" --seed "$seed" input > /dev/null 2>&1; then
        echo "Accepted trailing garbage in seed: $seed" >&2
        exit 1
    fi
done

# UINT32_MAX must reach the algorithm switch (and fail there as a bad
# usage), not be rejected by the numeric parser as too large. One past
# the maximum must be rejected by the parser.
if "$XXHSUM" -H4294967295 input > /dev/null 2>err; then
    echo 'Accepted an unknown algorithm' >&2
    exit 1
fi
if grep -q 'numeric value too large' err; then
    echo 'Rejected UINT32_MAX as too large' >&2
    exit 1
fi
if "$XXHSUM" -H4294967296 input > /dev/null 2>err; then
    echo 'Accepted a value larger than UINT32_MAX' >&2
    exit 1
fi
grep -q 'numeric value too large' err

echo 'CLI numeric limits: OK'
