# 00 · Prerequisites

## Goal

By the end of this step you have:

- `sbx` installed
- `sbx` signed in with your Docker account
- a default global network policy in place
- Docker with `buildx`

## Before you start

- **A Docker account.** `sbx` requires you to sign in with one:
  <https://hub.docker.com/signup>.
- **Docker with `buildx`.** Docker Desktop includes it. On Linux, install the
  `docker-buildx-plugin` package. Verify:

  ```bash
  docker buildx version
  ```

## 1. Install `sbx`

Install `sbx` with the official documentation for your platform (macOS,
Windows or Ubuntu). This README does not repeat those instructions.

- Overview: <https://docs.docker.com/ai/sandboxes/>
- Install: <https://docs.docker.com/ai/sandboxes/install/>

The workshop was designed with `sbx` v0.56.0.

Verify:

```bash
sbx version      # prints the installed version
```

## 2. Sign in

```bash
sbx login        # opens a browser; sign in with your Docker account
```

Verify:

```bash
sbx ls           # lists sandboxes (an empty list is fine); an auth error means login failed
```

## 3. Choose the default network policy

The default policy is global: it applies to all sandboxes. It sets what a
sandbox can reach before you add your own network rules.

When you first use `sbx`, it asks you to choose a default policy. The
workshop assumes that your starting configuration is `balanced`. If you
chose `balanced`, skip the command below and only run the verification.

If you are not sure, or you chose a different policy, run:

```bash
sbx policy reset             # removes all custom rules, restarts the daemon, stops running sandboxes
```

After the reset, `sbx` asks you to choose a default policy again. Choose
`balanced`.

Verify:

```bash
sbx policy ls    # lists all active policy rules
```

To see exactly which hosts the policy permits, inspect it:

```bash
sbx policy inspect local-policy
```
