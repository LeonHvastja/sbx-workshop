# Docker Sandboxes (sbx) workshop

Slides and other material are saved to https://drive.google.com/drive/folders/1jKkV0O4wpRwGNTiKxRK90TQl2OmTbEXB

Hands-on workshop for [Docker Sandboxes](https://docs.docker.com/ai/sandboxes/):
run coding agents in microVM sandboxes, then add network rules, mounts,
secrets, kits and environment files step by step.

You bring **your own project**. This repo ships no demo app. Each step
folder holds a short README (Goal · Run · Verify) and the files
that step needs. Run every command **from the step folder** unless the
README says otherwise.

| Step | Topic |
| --- | --- |
| [00-prerequisites](00-prerequisites/) | Install `sbx`, sign in with your Docker account, choose the default network policy |
| [01-run](01-run/) | Run your own coding agent in a sandbox, in an empty folder |
| [02-mounts](02-mounts/) | `shell` sandboxes, mounts, `sbx cp`, a shell in the OpenCode sandbox, clone mode explained |
| [03-network](03-network/) | Closed network: open httpbin.org for the shell sandbox, then sference for OpenCode |
| [04-secrets](04-secrets/) | The sference API key as a custom secret, injected by the host proxy |
| [05-mixin](05-mixin/) | Add mixin kits to the built-in `opencode` kit: sference (network, key, config), httpbin.org, and the step 02 mounts |
| [06-kit](06-kit/) | Build your own workload kit: OpenCode on plain Ubuntu |
| [07-sbxenv](07-sbxenv/) | Declare everything in `sbxenv.yaml`, add resource limits |

## Conventions

| Placeholder | Replace with |
| --- | --- |
| `<path-to-your-project>` | Absolute path to your own project (the sandbox workspace) |
| `<agent>` | The coding agent you use in step 01: `claude`, `codex` or `copilot` |
| `<path-to-this-repo>` | Absolute path to your clone of this workshop repo |

- Demo service: [httpbin.org](https://httpbin.org). It needs no account and
  shows clearly whether a request got through (`/get`, `/headers`).
- LLM provider: sference, with one key that the presenter shares on the day.
  `sbx` prompts for it. Never paste the key into a file, this repo or a chat.
- All image and tool versions are pinned. Nothing uses `latest`.
- Kits and env files live in the step folder, **outside** your project, so
  the agent can't edit what runs on your host.
- Sandbox names start with `ws-` so `sbx ls` stays readable. You do not have
  to remove sandboxes between steps. To stop and remove them after the
  workshop, see [After the workshop](07-sbxenv/README.md#after-the-workshop-optional).

`sbx env` and several kit flags are **experimental**, so names and output can
change between releases. If something doesn't match, check `sbx <command>
--help` and the [docs](https://docs.docker.com/ai/sandboxes/).
