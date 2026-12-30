"""Comprueba que el adaptador Java usa firmas existentes y accesibles."""
from pathlib import Path
import re,subprocess
dump=subprocess.check_output(["dexdump","-d","build/dex/classes.dex"]).decode()
links=set(re.findall(r'Lcom/xupertv/plus/tv/(Cinema|NativeTvController|TvItem|FastTV);\.([\w$]+):([^ ]+?) //',dump))
assert len(links)>40
for cls,name,desc in links:
    if cls=="Cinema" and name in ("getContext","invalidate","getHeight","getWidth"):
        continue
    folder="ui" if cls=="Cinema" else "player" if cls=="FastTV" else "build/base/smali"
    code=Path(folder,"com/xupertv/plus/tv",cls+".smali").read_text()
    target=name+("" if "(" in desc else ":")+desc
    assert any(line.startswith((".method ",".field ")) and line.endswith(" "+target) and " private " not in line for line in code.splitlines()),target
rd_links=set(re.findall(r'Lrd/(Data);\.([\w$]+):([^ ]+?) //',dump))
assert rd_links
for cls,name,desc in rd_links:
    code=Path("channels/rd",cls+".smali").read_text()
    target=name+("" if "(" in desc else ":")+desc
    assert any(line.startswith((".method ",".field ")) and line.endswith(" "+target) and " private " not in line for line in code.splitlines()),target
print("Referencias verificadas",len(links)+len(rd_links))
