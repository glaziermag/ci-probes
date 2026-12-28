#!/bin/bash
# prints the release, the APT architecture variant and what g++ targets when no -march is given
. /etc/os-release
echo "RESULT $1: $PRETTY_NAME"
echo "RESULT $1: variant $(apt-config dump | grep -i 'Architecture-Variants "' || echo none)"
echo "RESULT $1: $(g++ --version | head -1)"
echo "RESULT $1: default$(g++ -Q --help=target | grep -E '^ +-march=' | tr -s ' \t' ' ')"
printf '#include <map>\n#include <string>\nstatic std::map<std::string,int> m{{"a",1},{"b",2}};\nint f(){return m.size();}\n' > /tmp/t.cc
g++ -O2 -fPIC -c /tmp/t.cc -o /tmp/t.o
echo "RESULT $1: AVX instructions in a static std::map built with g++ -O2: $(objdump -d --no-show-raw-insn /tmp/t.o | grep -cE ':\s+v')"
