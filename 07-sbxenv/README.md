# 07 · sbxenv.yaml and resource limits

## Goal

Replace every flag from steps 01–06 with one declarative file,
[`sbxenv.yaml`](sbxenv.yaml), and cap the sandbox's CPU and memory.
`sbx env` is **experimental**.

| Earlier step | `sbxenv.yaml` field |
| --- | --- |
| 01 agent + project | `agent: workshop-kit`, `workspace:` |
| 05–06 kits | `kits:` with `source` (workload + three mixins) |
| 05–06 `--mount` for `mounts-kit` | `mounts:` → this step's `shared-docs/` (`/workshop/scratch` stays managed by sbx) |
| 02 read-only extra mount | `additionalWorkspaces:` (`kits` read-only at `/workshop/kits`) |
| 05–06 secrets + binding approval | `secrets:` (sandbox-scoped) + `bindings:` |
| new | `sandboxOptions.cpus: 2`, `memory: 2g` |

The kits in [`kits/`](kits/) are copies of the ones from steps 05 and 06.
`mounts:` fixes the host folder for `/workshop/docs`, so nobody types
`--mount` any more. `/workshop/scratch` isn't listed, so sbx manages its
folder. These kits are copies in a different directory, so it is a new
folder, not the one from step 05 or 06. Kit mounts can't be read-only, so the
read-only mount stays in `additionalWorkspaces`.

The secrets are in the file too, so `sbx env run` doesn't prompt for them.
They are stored for this sandbox only and removed with it.

## Run

Edit **one line** in `sbxenv.yaml`: `workspace:` → the absolute path of your
project. Then, from `07-sbxenv/`:

```bash
read -rs SFERENCE_API_KEY && export SFERENCE_API_KEY   # paste the workshop key (not echoed); read by the secret `command`

sbx env run                        # approve the plan, create the sandbox `ws-env`, attach the agent
```

`sbx env run` again later reattaches without provisioning anything again.

## Verify

In a **second host terminal**, from `07-sbxenv/`, open one shell inside the
sandbox:

```bash
sbx exec -it ws-env bash
```

Inside the **sandbox**:

```bash
# resource limits
nproc                     # 2
free -h                   # total ~2 GiB (minus kernel overhead)

# everything from earlier steps, declared instead of typed
cat /etc/os-release | head -2                                              # Ubuntu (workshop-kit)
cat ~/.config/opencode/opencode.jsonc                                      # sference-kit
curl -s -o /dev/null -w "HTTP %{http_code}\n" https://httpbin.org/bearer   # 200 (httpbin-kit)
env | grep -E '^(SFERENCE_API_KEY|HTTPBIN_TOKEN)='                        # sentinels only
ls /workshop/docs                                                          # mounts-kit, from mounts:
ls /workshop/scratch                                                       # empty: this kit copy's own folder
date > /workshop/scratch/env.txt                                           # mounts-kit, read-write
touch /workshop/kits/x                                                     # Read-only file system
exit
```

On the **host**, from `07-sbxenv/`:

```bash
sbx inspect ws-env        # /workshop/scratch: this step's own folder sbx manages
```

## After the workshop (optional)

Running sandboxes use memory and CPU on your machine. Stop or remove the
sandboxes you no longer need. All workshop sandboxes start with `ws-`.

On the **host**:

```bash
sbx ls                                   # the workshop sandboxes
sbx stop <name>                          # stop a sandbox; its data stays
sbx rm --force <name>                    # remove a sandbox; your project files stay
```

The folders sbx manages for `/workshop/scratch` (one each for steps 05,
06 and 07) stay after `sbx rm`. Note their paths with `sbx inspect` first,
then delete them once the sandboxes are gone.

From `07-sbxenv/`, remove the `sbx env` sandbox and its bindings:

```bash
sbx env rm --prune-bindings
```

All workshop secrets were stored with `--sandbox` (steps 04–06) or by
`sbxenv.yaml`, so they were removed with their sandboxes. Check that none is
left:

```bash
sbx secret ls
```

From the repo root, remove the files that the sandboxes wrote:

```bash
rm -f 02-mounts/scratch/*.txt
```
