#!/bin/bash
# the reproduction from the PR text, exactly as written, with exit codes
cd "$(mktemp -d)" && npm init -y >/dev/null
npm i @pact-foundation/pact-core@20.3.0 >/dev/null 2>&1
qemu-x86_64 -cpu Nehalem "$(which node)" -e "require('@pact-foundation/pact-core').makeConsumerPact('c', 'p', 3)"
echo "EXACT 20.3.0 rc=$?"
npm i @pact-foundation/pact-core@20.2.0 >/dev/null 2>&1
qemu-x86_64 -cpu Nehalem "$(which node)" -e "require('@pact-foundation/pact-core').makeConsumerPact('c', 'p', 3)"
echo "EXACT 20.2.0 rc=$?"
exit 0
