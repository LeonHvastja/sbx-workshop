# 03 · Network permissions

## Goal

By the end of this step you have:

- checked that the network starts closed
- allowed httpbin.org globally, for all sandboxes, and seen the request from
  the shell sandbox `ws-mounts` go from blocked to allowed
- allowed `api.sference.com` only for the OpenCode sandbox `ws-oc`, and seen
  the error change from blocked to an authentication error
- seen where to manage network rules in the `sbx` UI
- kept `ws-oc` for step 04, which adds the API key

## Before you start

- You need the sandboxes `ws-mounts` and `ws-oc` from step 02.
- Run all host commands from this folder (`03-network/`).
- The policy commands (`sbx policy ...`) run **on the host**. Keep a host
  terminal open next to the sandbox shell.

## 0. Check that the network is closed

On the **host**:

```bash
sbx policy check network httpbin.org        # must say: Denied
sbx policy check network api.sference.com   # must say: Denied
```

If either command says Allowed, you have the `allow-all` preset or an old
rule. Close the network: run `sbx policy reset` and select `balanced` when it
prompts for a preset. The reset removes all your custom rules and restarts the
daemon, which stops running sandboxes.

## Part 1: shell sandbox and httpbin.org

**1. Blocked.** Enter the shell sandbox from step 02:

```bash
sbx run --name ws-mounts
```

Inside the **sandbox**:

```bash
curl -s -w '\nHTTP %{http_code}\n' https://httpbin.org/get     # HTTP 403
```

The proxy blocks the request and answers with `403`. The body says why, for
example `Approval required for httpbin.org`.

**2. Allow this host for all sandboxes.** On the **host**:

```bash
sbx policy log ws-mounts                   # httpbin.org was blocked
sbx policy allow network httpbin.org       # global: every sandbox, this host only
sbx policy check network httpbin.org       # Allowed
```

A rule without `--sandbox` is global. It applies to every sandbox, also to
sandboxes that you create later.

**3. Allowed.** Inside the **sandbox**, repeat the call:

```bash
curl -s -w '\nHTTP %{http_code}\n' https://httpbin.org/get     # JSON echo, HTTP 200
curl -s -o /dev/null -w 'HTTP %{http_code}\n' https://example.com   # still 403: only httpbin.org is open
exit
```

Rules take effect immediately, with no restart.

## Part 2: OpenCode sandbox and sference

**4. Blocked.** On the **host**, start OpenCode in the sandbox from step 02.
It uses the config you copied in there:

```bash
sbx run --name ws-oc
```

Ask anything (*"what is 2+2?"*). The request fails. In a **second host
terminal**:

```bash
sbx policy log ws-oc            # api.sference.com was blocked
```

**5. Allow sference for this sandbox only.** On the **host**:

```bash
sbx policy allow network --sandbox ws-oc api.sference.com       # only ws-oc
sbx policy check network --sandbox ws-oc api.sference.com       # Allowed
sbx policy check network --sandbox ws-mounts api.sference.com   # Denied
```

With `--sandbox`, the rule applies to one sandbox. Other sandboxes stay
closed for this host.

**6. Authentication fails.** Ask OpenCode again. The error is now
`Error: Unauthorized`. The sference API sends this error, not the proxy. The
request gets through the network, but it has **no valid API key**.

## Manage rules in the UI

Run `sbx` with no arguments to open the interactive UI. There you can see
your sandboxes and add or revoke their network rules, as an alternative to
the `sbx policy` commands:

```bash
sbx
```

**Block sference again in the UI:**

1. In the UI, open the sandbox `ws-oc`.
2. Revoke the rule for `api.sference.com`.
3. Ask OpenCode again. The request fails with the network error from step 4,
   not with `Error: Unauthorized`. The proxy blocks the request before it
   gets to the sference API.
4. **IMPORTANT:** In the UI, allow `api.sference.com` for `ws-oc` again.

Keep `ws-oc`: step 04 uses it.
