#!/bin/sh
# Rechecks every VC in smt2/ with cvc5 (each must be unsat).
for f in smt2/*.smt2; do
  r=$(python3 -I -c "
import cvc5, sys
from cvc5 import Kind
tm = cvc5.TermManager(); s = cvc5.Solver(tm); s.setOption('produce-models','false'); s.setOption('tlimit-per','120000')
p = cvc5.InputParser(s); p.setFileInput(cvc5.InputLanguage.SMT_LIB_2_6, sys.argv[1])
sm = p.getSymbolManager()
while True:
    c = p.nextCommand()
    if c.isNull(): break
    out = c.invoke(s, sm)
    if out.strip(): print(out.strip())
" "$f" 2>&1 | tail -1)
  printf '%-40s %s\n' "$(basename $f .smt2)" "$r"
done
