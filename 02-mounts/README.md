# 02 · Mounts

## Goal

By the end of this step you have:

- a plain `shell` sandbox, explored in its most empty state
- a second sandbox on the same workspace, with extra read-write and
  read-only mounts
- moved files in and out of a sandbox with mounts and with `sbx cp`
- opened a shell in an agent sandbox with `sbx exec -it`
- an OpenCode sandbox with its config, ready for step 03

## Before you start

Run all host commands from this folder (`02-mounts/`). `$PWD` expands on
the host, so the commands use absolute paths.

For `<path-to-your-project>`, use **a directory outside this workshop
repo**.

## Part 1: a plain shell sandbox

The built-in **`shell`** kit is a blank sandbox with **no coding agent**.
Its entrypoint is a shell, so `sbx run` puts you straight into it.

Create the sandbox with only your project mounted, and enter it:

```bash
sbx create --name ws-shell shell <path-to-your-project>
sbx run --name ws-shell
```

Everything below runs **inside the sandbox**:

```bash
pwd          # same absolute path as your project on the host
ls           # your project files
echo ~       # /home/agent, not your host home
ls ~         # the sandbox's own home, no host files
ls /         # the sandbox's own root filesystem
ls <path-to-this-repo>/02-mounts   # No such file or directory: not mounted
ls /workshop/docs                  # No such file or directory: not mounted
exit
```

### What a sandbox can and can't see

| Can | Can't |
| --- | --- |
| Read and write your project. It is mounted at the **same absolute path**, so edits show up on the host right away | The rest of your host filesystem (home directory, `~/.ssh`, other repos) |
| Use its own Docker daemon, packages and filesystem, which stay inside the VM | Your host Docker daemon, images or containers |

## Part 2: a second sandbox with extra mounts

One workspace can have more than one sandbox. Each sandbox has its own name
and its own mounts. Create a second sandbox on the same project, this time
with extra mounts:

| Mount | Syntax (after the `shell` argument) |
| --- | --- |
| Primary workspace (read-write, same path inside) | `<path-to-your-project>` (first path; defaults to the current dir) |
| Additional read-write | `"$PWD/scratch"` |
| Additional read-only | `"$PWD/shared-docs:ro"` |
| Additional, custom target | `"$PWD/shared-docs:/workshop/docs:ro"` |

```bash
sbx create --name ws-mounts shell <path-to-your-project> \
  "$PWD/scratch" "$PWD/shared-docs:ro" "$PWD/shared-docs:/workshop/docs:ro"
sbx ls                                   # ws-shell and ws-mounts, same workspace
```

Open `02-mounts/scratch/` in a file explorer or your IDE, and keep it
visible. The sandbox writes a file into this folder below.

Enter the sandbox:

```bash
sbx run --name ws-mounts
```

Inside the **sandbox**:

```bash
cd <path-to-this-repo>/02-mounts         # works now: extra mounts keep their host paths inside

# read-only mount: the write fails
echo hack >> shared-docs/api-notes.md    # Read-only file system
ls /workshop/docs                        # same files, custom path

# read-write mount: the write works
date > scratch/from-sandbox.txt
cat scratch/from-sandbox.txt
exit
```

The file `from-sandbox.txt` appears in `scratch/` in your file explorer or
IDE right away.

## Part 3: copy files without a mount

Mounts are fixed when you create the sandbox. To move a single file in or
out of a sandbox, use `sbx cp`. It makes a one-time copy: later edits on
either side do not sync. Always give the sandbox side as an absolute path.
On the **host**:

```bash
# host -> sandbox (to a path that is not mounted)
sbx cp shared-docs/api-notes.md ws-mounts:/tmp/
sbx exec ws-mounts ls -l /tmp/api-notes.md

# sandbox -> host
sbx exec ws-mounts sh -c 'date > /tmp/copied-out.txt'
sbx cp ws-mounts:/tmp/copied-out.txt scratch/
cat scratch/copied-out.txt
```

## Part 4: a shell in an agent sandbox

Create a sandbox with the built-in **`opencode`** agent. The first create
pulls the OpenCode image. This can take a minute.

```bash
sbx create --name ws-oc opencode <path-to-your-project>
```

Try to run it:

```bash
sbx run --name ws-oc
```

OpenCode starts, not a shell. List the models with `/models`: you see only
OpenCode's built-in free models. The workshop uses its own provider,
sference, which is not configured yet. Quit OpenCode with `Ctrl+C`.

The entrypoint of an agent kit is the agent, so `sbx run` always starts
OpenCode. To get a shell, use `sbx exec -it`:

```bash
sbx exec -it ws-oc bash
```

Inside the **sandbox**, look at the OpenCode config folder:

```bash
ls ~/.config/opencode                   # opencode.json: the kit's default config
cat ~/.config/opencode/opencode.json
exit
```

On the **host**, copy the workshop config in with `sbx cp`, as in Part 3. It
replaces the kit's default `opencode.json`:

```bash
sbx cp opencode.json ws-oc:/home/agent/.config/opencode/opencode.json
sbx exec ws-oc cat /home/agent/.config/opencode/opencode.json
```

The config adds a `sference` provider with two models (GLM Flash and DeepSeek
Flash). Its API key is a fixed placeholder,
`sbx-workshop-sference-placeholder`, not a real key. Step 04 maps the
placeholder to the real key.

## Run OpenCode again

Start OpenCode with the new config:

```bash
sbx run --name ws-oc
```

List the models with `/models`: you now see only the sference models (GLM
Flash and DeepSeek Flash). Do not send a request yet: you use the models in
step 03. Quit OpenCode with `Ctrl+C`.

## Good to know: clone mode

By default sbx uses **direct mode**: the host directory is mounted, so edits
appear on the host immediately. With `--clone`, the sandbox works on its own
standalone Git clone of your repository instead. Nothing syncs back
automatically. You fetch the commits from the sandbox when you want them.
This workshop uses direct mode only. See `sbx create --help` and the
[docs](https://docs.docker.com/ai/sandboxes/) to try clone mode on your own.

## Clean up

Keep `ws-mounts` and `ws-oc`: step 03 uses both. You can remove `ws-shell`:

```bash
sbx rm ws-shell
```
