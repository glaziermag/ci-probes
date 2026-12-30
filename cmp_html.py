import sys, difflib
from html.parser import HTMLParser
from pathlib import Path
# usage: cmp_html.py old new -> per page: visible text lines old/new and the differing lines
class T(HTMLParser):
    def __init__(s): super().__init__(); s.o=[]; s.skip=0
    def handle_starttag(s,t,a):
        if t in("script","style"): s.skip+=1
    def handle_endtag(s,t):
        if t in("script","style") and s.skip: s.skip-=1
    def handle_data(s,d):
        d=" ".join(d.split())
        if d and not s.skip: s.o.append(d)
def text(p):
    t=T(); t.feed(p.read_text(encoding="utf-8")); return t.o
old,new=Path(sys.argv[1]),Path(sys.argv[2])
for p in sorted(old.rglob("*.html")):
    r=p.relative_to(old); q=new/r
    if not q.exists(): print("MISSING",r); continue
    a,b=text(p),text(q); d=[l for l in difflib.unified_diff(a,b,lineterm="",n=0) if l[:1] in "+-" and l[:3] not in("+++","---")]
    print(f"{r}: {len(a)} / {len(b)} text pieces, {len(d)} differ"); [print("   ",l[:150]) for l in d[:10]]
gone={p.relative_to(new) for p in new.rglob("*.html")}^{p.relative_to(old) for p in old.rglob("*.html")}
bad=[p.relative_to(old) for p in old.rglob("*.html") if not (new/p.relative_to(old)).exists() or text(p)!=text(new/p.relative_to(old))]
print("pages only in one build:",sorted(map(str,gone)),"| pages with different text:",sorted(map(str,bad))); sys.exit(bool(gone or bad))
