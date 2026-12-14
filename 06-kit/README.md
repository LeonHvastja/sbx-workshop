# 06 · Build a custom workload kit

## Goal

Build your own **workload kit** from a plain `ubuntu:24.04` image:
[`kits/workshop-kit/`](kits/workshop-kit/). It has two files:

| File | What it does |
| --- | --- |
| [`workshop-kit.dockerfile`](kits/workshop-kit/workshop-kit.dockerfile) | Ubuntu + the `agent` user + the OpenCode binary. `ENTRYPOINT ["opencode"]` |
| [`workshop-kit.yaml`](kits/workshop-kit/workshop-kit.yaml) | Only `sbx@1`: sbx launches the image's `ENTRYPOINT` as the agent |

What `sbx` needs from any workload image:

- `bash`, `curl`, `git` and CA certificates.
- A non-root user `agent` with UID 1000 and home `/home/agent`, set with
  `USER agent`. Ubuntu's own `ubuntu` user already has UID 1000, so the
  Dockerfile removes it first.
- A launch command (`ENTRYPOINT`).

Everything else comes from the three mixins from step 05, copied into
[`kits/`](kits/): `sference-kit`, `httpbin-kit` and `mounts-kit`. A workload
decides what runs. Mixins add to any workload, the built-in `opencode` one
(step 05) or your own.

## Run

From `06-kit/`, on the **host**. Create a sandbox from your workload plus the
three mixins. As in step 05, `--mount` points `/workshop/docs` at this step's
own `shared-docs/`. `/workshop/scratch` has no `--mount`, so it uses the
folder sbx manages. This is a copy of `mounts-kit` from a different
directory, so it gets a new, empty folder, not the one from step 05:

```bash
sbx create --name ws-kit \
  --kit ./kits/sference-kit \
  --kit ./kits/httpbin-kit \
  --kit ./kits/mounts-kit \
  --mount "$PWD/shared-docs:/workshop/docs" \
  ./kits/workshop-kit <path-to-your-project>
```

`sbx` builds the workload image (the first build takes a minute) and
`sference-kit`, then asks you to **approve the credential bindings**
(`sference` → `api.sference.com`, `httpbin` → `httpbin.org`). Approve them.

`sbx create` also asks for any missing secret values during setup. You can
enter them there, or skip the prompt and set them by hand, **only for this
sandbox** (`--sandbox`):

```bash
sbx secret set sference --sandbox ws-kit       # paste the workshop key when prompted
printf '%s' workshop-dummy-token-123 | sbx secret set httpbin --sandbox ws-kit
sbx secret ls --sandbox ws-kit                 # shows what is stored, either way
```

Start OpenCode and ask anything. It answers through sference:

```bash
sbx run --name ws-kit
```

Then ask: *"Call https://httpbin.org/headers with curl and tell me which
Authorization header arrived."* It reports the dummy token, which the proxy
added. The sandbox itself never had it.

## Verify

`sbx run` keeps the terminal attached to OpenCode. In a **second host
terminal**, open a shell in the sandbox:

```bash
sbx exec -it ws-kit bash
```

Inside the **sandbox**:

```bash
# the workload: our image
cat /etc/os-release | head -2       # Ubuntu, not the Debian-based built-in kit
opencode --version                  # v2.5.0, from our Dockerfile

# the mixins, same as in step 05
cat ~/.config/opencode/opencode.jsonc                                      # sference-kit
env | grep -E '^(SFERENCE_API_KEY|HTTPBIN_TOKEN)='                         # sentinels only
curl -s -o /dev/null -w "HTTP %{http_code}\n" https://httpbin.org/bearer   # 200 (httpbin-kit)
ls /workshop/docs                                                          # mounts-kit, --mount
ls /workshop/scratch                                                       # empty: not step 05's folder
date > /workshop/scratch/from-kit.txt
exit
```

On the **host**:

```bash
sbx policy ls ws-kit --source kit   # api.sference.com and httpbin.org, from the mixins
sbx inspect ws-kit                  # /workshop/scratch: a different folder than for ws-mixin
```

Changed the kit? Kit settings are fixed when the sandbox is created, so
`sbx rm --force ws-kit` (its secrets go with it) and create it again, or use
a new `--name`.

## Troubleshooting

**`OCI exporter is not supported for the docker driver`**

`sbx` builds the kit's Dockerfile with `docker buildx`. Docker's default
builder uses the `docker` driver, which can't export OCI images. You need
either a builder with another driver, or the containerd image store.

Option 1: a `docker-container` builder (one-time setup):

```bash
docker buildx ls                                    # which builder is active (marked with *)?
docker buildx create --name sbx-kits --driver docker-container --use
docker buildx inspect --bootstrap                   # start it and confirm the driver
```

Already have such a builder? It must be the *active* one. Select it with
`docker buildx use <name>`, or for a single shell `export BUILDX_BUILDER=<name>`.

Option 2: turn on the containerd image store (Docker Desktop: Settings →
General → "Use containerd for pulling and storing images"; Docker Engine: set
`{"features": {"containerd-snapshotter": true}}` in `/etc/docker/daemon.json`
and restart the daemon).

Then re-run the `sbx run` command.
