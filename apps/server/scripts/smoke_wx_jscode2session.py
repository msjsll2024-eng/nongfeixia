import urllib.request, urllib.parse, json, sys, time
appid = "wx735e9a0ee1368fa0"
secret = "c4d1faa485d8b2da47e7bb0ebee8a5bb"
code = "FAKE_CODE_SMOKE_" + str(int(time.time()))
params = urllib.parse.urlencode(dict(appid=appid, secret=secret, js_code=code, grant_type="authorization_code"))
url = "https://api.weixin.qq.com/sns/jscode2session?" + params
try:
    with urllib.request.urlopen(url, timeout=12) as f:
        body = f.read().decode("utf-8", "replace")
        status = f.status
except Exception as e:
    print("network_err:", repr(e))
    sys.exit(1)
print("http_status:", status)
try:
    d = json.loads(body)
except Exception as e:
    print("json_err:", e, "raw:", body[:200])
    sys.exit(2)
for k in ["openid","session_key","unionid","errcode","errmsg"]:
    if k in d and d[k] is not None:
        v = d[k]
        if isinstance(v,str) and k in ("openid","session_key","unionid"):
            v = v[:10] + "..." + v[-4:] + " (len=%d)" % len(v)
        print("%s = %s" % (k, v))
