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
