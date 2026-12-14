# 01 · Run a coding agent in a sandbox

## Goal

By the end of this step you have:

- created a sandbox that runs your own coding agent
- seen that the agent runs in a separate virtual machine

## Before you start

- **A subscription for a coding agent:** `claude`, `codex` or `copilot`. No
  subscription? Follow along with a neighbour. Later steps need no
  subscription.

## Run

**Create a new, empty folder** and start an agent in it. Do not use an
existing project folder. Replace `<agent>` with the agent you have a
subscription for: `claude`, `codex` or `copilot`.

```bash
mkdir -p ~/sbx-hello
cd ~/sbx-hello
sbx run <agent>
```

`sbx run` uses the current directory as the workspace. If a sandbox with the
same agent and workspace exists, `sbx run` starts that sandbox. If not, it
creates a new sandbox.

The first run pulls the agent image. Later run will reuse it, unless it got updated.

## Try it

Spend a minute or two with the agent. Ask it:

- *"List the files in my home directory."* The agent shows `/home/agent`,
  not your home directory. The agent runs in a virtual machine with its own
  system.
- *"Create a hello-world app in this folder and run it."* The new files
  appear in `~/sbx-hello` on the host.

## List your sandboxes

Quit the agent to leave the sandbox. On the host, list all your sandboxes:

```bash
sbx ls
```
