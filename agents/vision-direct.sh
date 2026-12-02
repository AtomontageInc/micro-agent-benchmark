#!/bin/sh
# Baseline: the model itself with no agent loop. Sends text (+ optional image $2)
# straight to an OpenAI-style endpoint. Shows the vision tasks are solvable.
#   OPENAI_URL (default https://ai.atomontage.team/api/chat/completions)
#   OPENAI_KEY_FILE (default ~/.config/openwebui.key)  MODEL (default Qwen3.8-Flash-Next)
url=${OPENAI_URL:-https://ai.atomontage.team/api/chat/completions}
kf=${OPENAI_KEY_FILE:-$HOME/.config/openwebui.key}; [ -f "$kf" ] || kf=$HOME/.config/openrouter.key
img=
[ -n "$2" ] && img=$(base64 < "$2" | tr -d '\n')
python3 -I - "$1" "$img" "${MODEL:-Qwen3.8-Flash-Next}" "$url" "$kf" <<'PY'
import sys,json,urllib.request
prompt,img,model,url,kf=sys.argv[1:6]
c=[{"type":"text","text":prompt}]
if img: c.append({"type":"image_url","image_url":{"url":"data:image/png;base64,"+img}})
req=urllib.request.Request(url,json.dumps({"model":model,"max_tokens":1024,"messages":[{"role":"user","content":c}]}).encode(),
 {"Content-Type":"application/json","Authorization":"Bearer "+open(kf).read().strip()})
print(json.load(urllib.request.urlopen(req,timeout=120))["choices"][0]["message"]["content"].strip())
PY
