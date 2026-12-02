# Running the CX micro agents

Condensed from the microagents guide (2026-12-02). Needs Go 1.27.4+, make, git.

```sh
git clone https://github.com/skycoin/skycoin-cx $HOME/skycoin-cx
(cd $HOME/skycoin-cx && make build)          # release alpha1 is too old
git clone https://github.com/skycoin/skycoin-cx-playground-android $HOME/skycoin-cx-playground-android
cd $HOME/skycoin-cx-playground-android/microagents-cx.tools
GOWORK=off go build -o ../build/microagents/backendstore .
```

Start the model backend (stub costs nothing; it only echoes, so use a live
model for real results):

```sh
A=$HOME/skycoin-cx-playground-android
$A/build/microagents/backendstore stub -listen localhost:18080
# live: keep the key in a chmod 600 file, never on the command line
backendstore serve -memo=false -provider openrouter \
  -upstream https://openrouter.ai/api/v1/chat/completions \
  -model qwen/qwen3.7-flash -listen localhost:18080   # key in OPENROUTER_API_KEY
```

Run the benchmark:

```sh
AGENT=femtoclaw CX=$HOME/skycoin-cx/bin/cx A=$A ./run.sh -v agents/cx-agent.sh
```

Agents: `femtoclaw`, `mimiclaw`, `zclaw`. Replies cut at max tokens are the
usual failure for reasoning models; see the guide's troubleshooting section.

## Open WebUI backend (Atomontage)

```sh
OPENWEBUI_KEY=$(cat ~/.config/openwebui.key) backendstore serve -memo=false \
  -provider openai -upstream https://ai.atomontage.team/api/chat/completions \
  -model Qwen3.8-Flash-Next -api-key-env OPENWEBUI_KEY -listen localhost:18080
```

## Results (2026-12-02, Qwen3.8-Flash-Next)

| Agent | Live | Native replay | Wasm replay |
|---|---|---|---|
| femtoclaw | 14/14 | 14/14 | 14/14 |
| mimiclaw | 14/14 | 14/14 | 14/14 |
| zclaw | 14/14 | 14/14 | 14/14 |

Recorded tapes are in `tapes/`; replay with `MODE=replay TAPEDIR=tapes` (add `WASM=1` for cx.wasm).
Bug found and fixed: `exact` matching failed when the model led with blank lines.

## Vision (level 3)

The current CX agents (femtoclaw, mimiclaw, zclaw) have no image input: `++p` is text only and
`backendstore` has no image handling, so all 7 vision tasks SKIP for them (2026-12-02).
Baseline `agents/vision-direct.sh` (Qwen3.8-Flash-Next, image sent directly): 7/7.
An agent that gains vision should drop its `exit 77` and answer from the image in `$2`.
