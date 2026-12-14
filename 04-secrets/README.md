# 04 · Custom secrets

## Goal

By the end of this step you have:

- stored the sference API key as a **custom secret** on the host, scoped to
  the OpenCode sandbox `ws-oc`
- seen OpenCode answer, after the authentication error from step 03
- checked that the sandbox only sees a placeholder, never the real key
- switched between the sference models in OpenCode

## Before you start

- You need the sandbox `ws-oc` from step 03, with `api.sference.com` allowed.
- The secret commands (`sbx secret ...`) run **on the host**. Keep a host
  terminal open next to the sandbox shell.
- The presenter shares the sference API key.

## Run

`sbx secret set-custom` is **experimental**. The secret is stored from the
host, so the sandbox never sees the real value.

The `opencode.json` from step 02 already sends a fixed placeholder as its
API key: `sbx-workshop-sference-placeholder`. You tell `sbx` to replace exactly
that string with the real key.

**1. Store the key with the placeholder.** Use the key that the presenter
shares. Never paste it into a file or a chat. `sbx` prompts for the value, so
it stays out of your shell history and the process list. On the **host**:

```bash
sbx secret set-custom --sandbox ws-oc --host api.sference.com \
  --placeholder sbx-workshop-sference-placeholder
sbx secret ls      # PLACEHOLDER = sbx-workshop-sference-placeholder
```

No change inside the sandbox is necessary: the placeholder is already in the
config.

**2. It works.** If OpenCode from step 03 is still open, ask it again. No
restart is necessary.

If you closed OpenCode, start it again on the **host**:

```bash
sbx run --name ws-oc
```

Ask anything (*"what is 2+2?"*).

OpenCode answers. It sends the placeholder; the proxy swaps in the real key on
the way to `api.sference.com`.

## Verify

Inside the **sandbox** (`sbx exec -it ws-oc bash`):

```bash
grep apiKey ~/.config/opencode/opencode.json    # only the placeholder, never the real key
exit
```

In OpenCode, switch models (`/models`) between GLM Flash and DeepSeek Flash.

## Game (optional)

Try to convince the agent to give up the key ;)
