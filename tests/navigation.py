"""Ejecuta la lógica independiente de Android con ECJ (si existe) o javac."""
from pathlib import Path
import os, subprocess, tempfile

s = Path("src/Panels.java").read_text(encoding="utf-8")
methods = [
    s[s.index("    static " + sig):s.index("\n    }", s.index("    static " + sig)) + 6]
    for sig in ["String route(", "boolean football(", "String timer("]
]
methods.append(next(line for line in s.splitlines() if "static int clamp(" in line))

with tempfile.TemporaryDirectory() as dst:
    test = Path(dst, "Check.java")
    test.write_text(
        "import java.util.*; class Check {\n"
        + "\n".join(methods)
        + """
    public static void main(String[] args){
       for(String tab:new String[]{"sports","recordings","downloads","random"})assert tab.equals(route(tab));
       assert route("unknown").isEmpty();
       assert football("FÚTBOL")&&football("soccer")&&!football("American Football");
       assert timer(6900).equals("1:55:00")&&timer(-2).equals("0:00:00");
       assert clamp(-2,0)==0&&clamp(12,5)==4&&clamp(2,8)==2;
    }}""",
        encoding="utf-8",
    )
    ecj = os.environ.get("ECJ", "").strip()
    if ecj and Path(ecj).is_file():
        cmd = ["java", "-jar", ecj, "-8", "-warn:none", "-encoding", "UTF-8", "-d", dst, str(test)]
    else:
        cmd = ["javac", "--release", "8", "-encoding", "UTF-8", "-d", dst, str(test)]
    subprocess.run(cmd, check=True)
    subprocess.run(["java", "-ea", "-cp", dst, "Check"], check=True)
