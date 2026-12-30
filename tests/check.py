"""Comprueba que el adaptador Java usa firmas existentes y accesibles."""
from pathlib import Path
import re,subprocess
dump=subprocess.check_output(["dexdump","-d","build/dex/classes.dex"]).decode()
links=set(re.findall(r'Lcom/xupertv/plus/tv/(Cinema|NativeTvController|TvItem);\.([\w$]+):([^ ]+?) //',dump))
assert len(links)>40
for cls,name,desc in links:
    if cls=="Cinema" and name in ("getContext","invalidate","getHeight","getWidth"):
        continue
    folder="ui" if cls=="Cinema" else "build/base/smali"
    code=Path(folder,"com/xupertv/plus/tv",cls+".smali").read_text()
    target=name+("" if "(" in desc else ":")+desc
    assert any(line.startswith((".method ",".field ")) and line.endswith(" "+target) and " private " not in line for line in code.splitlines()),target
print("Referencias verificadas",len(links))
