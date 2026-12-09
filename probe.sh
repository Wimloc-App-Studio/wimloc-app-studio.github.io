#!/bin/bash
mkdir -p /tmp/o; cd /tmp/o
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36'
python3 - <<'P'
import json, urllib.request, urllib.parse, time, io, zipfile, csv
UA={"User-Agent":"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124.0 Safari/537.36","Accept":"application/json,text/plain,*/*"}
def get(u):
    try:
        with urllib.request.urlopen(urllib.request.Request(u,headers=UA),timeout=40) as r: return r.read()
    except Exception as e: return ("ERR "+repr(e)).encode()
out={}
syms=["AXW-FR","DG-FR","VK-FR","GE","CLA-FR","VCT-FR","SHELL-NL","SFL","TTE-FR","BKNG",".STOXX50E",".SPX",".IXIC","QDT-FR","SW-FR","EQNR","SWK","LI-FR","CRI-FR","BGO-FR","VIRI-FR"]
for s in syms:
    for rng in ["ALL","5Y","10Y","MAX"]:
        t=get("https://ts-api.cnbc.com/harmony/app/charts/"+rng+".json?symbol="+urllib.parse.quote(s,safe=""))
        try:
            bars=json.loads(t)["barData"]["priceBars"]
            out[f"{s}|{rng}"]={"n":len(bars),"first":bars[0]["tradeTime"] if bars else None,"bars":[[b["tradeTime"][:8],b["close"]] for b in bars if b["tradeTime"][:6] in ("202012","202101","202102","202105","202106","202109","202112")]}
        except Exception as e:
            out[f"{s}|{rng}"]={"err":t[:150].decode("utf-8","replace")}
        time.sleep(0.3)
# stooq daily
for s in ["ge.us","dg.fr","axw.fr"]:
    out["stooq|"+s]=get(f"https://stooq.com/q/d/l/?s={s}&d1=20201228&d2=20210108&i=d")[:300].decode("utf-8","replace")
z=get("https://www.ecb.europa.eu/stats/eurofxref/eurofxref-hist.zip")
try:
    t=zipfile.ZipFile(io.BytesIO(z)).read("eurofxref-hist.csv").decode()
    rows=[r for r in csv.DictReader(io.StringIO(t)) if r["Date"] in ("2020-12-31","2021-02-08","2021-02-10","2021-06-01","2021-09-28","2021-12-31")]
    out["ecb"]=[{k:r[k] for k in ("Date","USD","GBP","DKK","NOK","CAD")} for r in rows]
except Exception as e: out["ecb"]=repr(e)
json.dump(out,open("out.json","w"),indent=0)
P
