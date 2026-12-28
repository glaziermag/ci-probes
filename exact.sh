#!/bin/bash
# the reproduction from the PR text, exactly as written, each version in its own empty directory
for v in 20.3.0 20.2.1 20.2.0; do
  cd "$(mktemp -d)"
  npm i @pact-foundation/pact-core@$v
  qemu-x86_64 -cpu Nehalem "$(which node)" -e "require('@pact-foundation/pact-core').makeConsumerPact('c', 'p', 3)"
  echo "EXACT $v rc=$?"
done
exit 0
