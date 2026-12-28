#!/bin/bash
# usage: oldcpu.sh label dir   runs the issue's one-liner in dir on this CPU and on emulated CPUs
label=$1; cd "$2" || exit 1
NODE=$(command -v node)
JS="require('@pact-foundation/pact-core').makeConsumerPact('c','p',3); console.log('ok')"
$NODE -e "$JS" >out.txt 2>err.txt; echo "RUN $label native rc=$? $(tail -1 out.txt)"
for cpu in Nehalem Haswell; do
  timeout 240 qemu-x86_64 -cpu $cpu $NODE -e "$JS" >out.txt 2>err.txt; rc=$?
  echo "RUN $label qemu-$cpu rc=$rc $(tail -1 out.txt) $(grep -oE 'uncaught target signal.*' err.txt | head -1)"
done
exit 0
