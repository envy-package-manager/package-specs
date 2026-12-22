#!/usr/bin/env bash
# Install each manifest given. envy fails an install whose products did not land.
# Carries on past a failure so one run reports every broken manifest, each as an
# annotation on the workflow run.
#
#   install.sh <manifest>...
set -Euo pipefail

failed=0

for manifest in "$@"; do
  name=${manifest##*/}
  echo "::group::$name"
  envy install --manifest "$manifest"
  status=$?
  echo "::endgroup::"

  if (( status != 0 )); then
    echo "::error title=$name::envy install failed"
    failed=1
  fi
done

exit "$failed"
