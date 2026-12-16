#!/usr/bin/env bash
# Replace secrets in exported Cisco configs with <redacted> before committing.
#
# Usage:  ./scripts/redact-configs.sh            (redacts every configs/*.txt)
#         ./scripts/redact-configs.sh file.txt   (redacts the files you name)
#
# Covers: enable/username secrets, type 7 passwords, OSPF MD5 keys,
# key-string lines and SNMP community strings.
# Always read the result before you commit it.

set -euo pipefail

if [ "$#" -gt 0 ]; then
  files=("$@")
else
  shopt -s nullglob
  files=(configs/*.txt)
fi

if [ "${#files[@]}" -eq 0 ]; then
  echo "No config files found. Export them to configs/*.txt first." >&2
  exit 1
fi

for f in "${files[@]}"; do
  # -i.bak works with both macOS (BSD) and Linux (GNU) sed.
  sed -E -i.bak \
    -e 's/(secret [0-9]+ ).*/\1<redacted>/' \
    -e 's/(secret )([^ ]+)$/\1<redacted>/' \
    -e 's/(password [0-9]+ ).*/\1<redacted>/' \
    -e 's/(password )([^ ]+)$/\1<redacted>/' \
    -e 's/(message-digest-key [0-9]+ md5 ([0-9]+ )?).*/\1<redacted>/' \
    -e 's/(key-string ).*/\1<redacted>/' \
    -e 's/(snmp-server community )[^ ]+/\1<redacted>/' \
    "$f"
  rm -f "$f.bak"
  echo "Redacted: $f"
done

echo
echo "Lines still containing 'secret', 'password' or 'key' (check these by eye):"
grep -n -i -E 'secret|password|key' "${files[@]}" \
  | grep -v -E '<redacted>|password-encryption|passwords min-length' || echo "  none"
