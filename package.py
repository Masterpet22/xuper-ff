"""Conserva recursos y bibliotecas de la base verificada."""
from zipfile import ZipFile, ZIP_DEFLATED
def enc(value):
    return value.encode("utf-16le")
with ZipFile("build/base.apk") as orig, ZipFile("build/assembled.apk") as src, ZipFile("build/unsigned.apk","w") as out:
    for item in orig.infolist():
        path=item.filename
        if path.startswith("META-INF/") and path.upper().endswith((".SF",".RSA",".DSA",".EC",".MF")):
            continue
        data=(src if path in {"classes.dex","classes2.dex","classes3.dex","classes4.dex"} else orig).read(path)
        if path=="AndroidManifest.xml":
            for old,new,count in [("com.xupertv.ffrd.tv","com.xupertv.ff22.tv",3),("2.1.0","2.2.0",1)]:
                assert data.count(enc(old))==count and len(old)==len(new)
                data=data.replace(enc(old),enc(new))
            assert data.count(bytes.fromhex("0800001012000000"))==1
            data=data.replace(bytes.fromhex("0800001012000000"),bytes.fromhex("0800001014000000"))
        out.writestr(item,data)
    out.write("build/dex/classes.dex","classes5.dex",compress_type=ZIP_DEFLATED)
