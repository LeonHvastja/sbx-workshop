# 05 · Add mixin kits

## Goal

Add three **mixins** to the built-in `opencode` kit you used in steps 03–04.
`httpbin-kit` and `mounts-kit` are one YAML file each, with no Dockerfile.
`sference-kit` also has a two-line Dockerfile, because it ships a file. Together
they declare what you did by hand before:

| Manual step | Mixin capability |
| --- | --- |
| `sbx policy allow network ... httpbin.org` (step 03) | [`httpbin-kit`](kits/httpbin-kit/httpbin-kit.yaml): `network-policy@1` → `runtime.allow: [httpbin.org]` |
| `sbx secret set-custom ...` (step 04) | [`httpbin-kit`](kits/httpbin-kit/httpbin-kit.yaml): `credential@1` service `httpbin` → `Authorization: Bearer %s` on httpbin.org |
| `sbx policy allow network ... api.sference.com` (step 03) | [`sference-kit`](kits/sference-kit/sference-kit.yaml): `network-policy@1` → `runtime.allow: [api.sference.com]` |
| `sbx secret set-custom ...` for sference (step 04) | [`sference-kit`](kits/sference-kit/sference-kit.yaml): `credential@1` service `sference` → `Authorization: Bearer %s` on api.sference.com |
| Copy `opencode.jsonc` into the sandbox (step 03) | [`sference-kit.dockerfile`](kits/sference-kit/sference-kit.dockerfile): `COPY` → `~/.config/opencode/opencode.jsonc` |
| Extra mount `"$PWD/scratch"` (step 02) | [`mounts-kit`](kits/mounts-kit/mounts-kit.yaml): `host-mount@1` → `/workshop/scratch` (host folder managed by sbx) |
| Extra mount `"$PWD/shared-docs:/workshop/docs:ro"` (step 02) | [`mounts-kit`](kits/mounts-kit/mounts-kit.yaml): `host-mount@1` → `/workshop/docs` |

## Run

From `05-mixin/`, on the **host**. Create a new sandbox from the built-in
`opencode` kit plus the three mixins. `mounts-kit` declares two mounts, and
they get their host folders in two different ways:

- `/workshop/docs` gets this step's `shared-docs/` (a copy of the step 02
  folder) through `--mount`.
- `/workshop/scratch` gets no `--mount`, so sbx creates and manages a host
  folder for it.

```bash
sbx create --name ws-mixin \
  --kit ./kits/httpbin-kit \
  --kit ./kits/mounts-kit \
  --kit ./kits/sference-kit \
  --mount "$PWD/shared-docs:/workshop/docs" \
  opencode <path-to-your-project>
```

- The first positional argument is the **workload** (`opencode`). `--kit` adds
  a **mixin** and can be repeated.
- In `--mount HOST:PATH`, `PATH` doesn't choose where the folder appears,
  because the kit already did that. It names the kit mount to back, so it must
  match a path the kit declares.
- Kits are fixed when a sandbox is created, so you can't add a mixin to
  `ws-oc`. A mixin always needs a new sandbox.

`sbx` builds `sference-kit` and asks you to **approve the credential
bindings** (`httpbin` → `httpbin.org`, `sference` → `api.sference.com`).
Approve them. The approval is saved in
`~/.config/sbx/credentials.yaml`.

`sbx create` also asks for any missing secret values during setup. You can
enter them there, or skip the prompt and set them by hand. By hand, you
store each one **only for this sandbox** (`--sandbox`). The httpbin value is a
dummy token, so you can see it arrive at httpbin.org later:

```bash
printf '%s' workshop-dummy-token-123 | sbx secret set httpbin --sandbox ws-mixin
sbx secret set sference --sandbox ws-mixin      # paste the workshop key when prompted
sbx secret ls --sandbox ws-mixin                # shows what is stored, either way
```

Start OpenCode and ask anything. It answers: the network rule, key and config
all came from `sference-kit`.

```bash
sbx run --name ws-mixin
```

A sandbox-scoped secret is removed together with its sandbox, so
`sbx rm ws-mixin` leaves nothing behind.

## Verify

`sbx run` keeps the terminal attached to OpenCode. In a **second host
terminal**, open a shell in the sandbox:

```bash
sbx exec -it ws-mixin bash
```

Inside the **sandbox**:

```bash
# network: allowed by httpbin-kit (no `sbx policy allow`)
curl -s -o /dev/null -w "HTTP %{http_code}\n" https://httpbin.org/get      # 200

# secret: the proxy adds the header, no -H needed
curl -s -o /dev/null -w "HTTP %{http_code}\n" https://httpbin.org/bearer   # 200
curl -s https://httpbin.org/headers         # "Authorization": "Bearer workshop-dummy-token-123"

# the sandbox only has a sentinel, never the token
echo $HTTPBIN_TOKEN

# sference-kit: the config file and the key sentinel
cat ~/.config/opencode/opencode.jsonc
echo $SFERENCE_API_KEY

# mounts: from mounts-kit, at the paths the kit chose
ls /workshop/docs                           # this step's shared-docs folder (--mount)
date > /workshop/scratch/from-mixin.txt     # the folder sbx manages
exit
```

On the **host**, find the folder sbx manages for `/workshop/scratch`:

```bash
sbx inspect ws-mixin                        # the host folders behind the kit mounts
```

Its `from-mixin.txt` is the file you just wrote.

## Kit mounts vs. command-line mounts

| | Command line (step 02) | `host-mount@1` in a kit |
| --- | --- | --- |
| Path inside the sandbox | You choose (same as host, or `HOST:TARGET`) | The kit chooses |
| Host folder | You choose | You choose with `--mount`, or sbx manages one |
| Read-only (`:ro`) | Yes | No: kit mounts are always read-write |

So `/workshop/docs` is writable here, unlike in step 02. Read-only extra
mounts come back with `additionalWorkspaces` in `sbxenv.yaml` (step 07).

Without `--mount`, sbx creates and keeps a host folder for each kit mount,
and it stays after `sbx rm`. The folder belongs to the kit's source
directory. Every sandbox created from `05-mixin/kits/mounts-kit` shares the
same folder. A copy of the kit somewhere else, like `06-kit/kits/mounts-kit`,
gets its own folder.

## How capabilities combine

| Capability | Workload (`opencode`) | Mixins | Result in the sandbox |
| --- | --- | --- | --- |
| Files | OpenCode image | `opencode.jsonc` (`sference-kit`) | Mixin files are layered onto the workload |
| Network | the built-in kit's AI and code hosts | `httpbin.org`, `api.sference.com` | Union of all kits. A deny anywhere still wins |
| Credentials | the built-in kit's providers | `httpbin`, `sference` | Union. The same service declared twice would conflict |
| Host mounts | none | `/workshop/scratch`, `/workshop/docs` | Union. The same path declared twice would conflict |
| Launch command | `opencode` | none | Only the workload decides what runs |

Step 06 goes one level down: instead of adding to the built-in `opencode`
workload, it builds its own workload from plain Ubuntu.
