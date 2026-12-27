#!/bin/bash

# Exit immediately if any command fails.
# https://stackoverflow.com/a/2871034
set -euxo pipefail

echo filename-escape-test-string > $'filename-escape-foo\nbar'

./xxhsum $'filename-escape-foo\nbar' | tee filename-escape-xxh64.txt
cat filename-escape-xxh64.txt
./xxhsum -c filename-escape-xxh64.txt
hexdump -C filename-escape-xxh64.txt

./xxhsum --tag $'filename-escape-foo\nbar' | tee filename-escape-xxh64-tag.txt
cat filename-escape-xxh64-tag.txt
./xxhsum -c filename-escape-xxh64-tag.txt
hexdump -C filename-escape-xxh64-tag.txt

# --literal-paths still escapes line breaks to keep one record per line.
./xxhsum --literal-paths $'filename-escape-foo\nbar' | cmp - filename-escape-xxh64.txt

file='filename-escape-foo\bar'
echo filename-escape-test-string > "$file"
hash=$(./xxhsum < "$file" | cut -d ' ' -f 1)
./xxhsum "$file" > filename-escape-xxh64.txt
[[ $(cat filename-escape-xxh64.txt) == "\\$hash  filename-escape-foo\\\\bar" ]]
[[ $(./xxhsum --literal-paths -c filename-escape-xxh64.txt) == "$file: OK" ]]
[[ $(./xxhsum --literal-paths "$file") == "$hash  $file" ]]
[[ $(./xxhsum --literal-paths --tag "$file") == "XXH64 ($file) = $hash" ]]
./xxhsum --literal-paths "$file" | ./xxhsum -c
rm "$file"

rm filename-escape-xxh64-tag.txt
rm filename-escape-xxh64.txt
rm $'filename-escape-foo\nbar'
