# syntax=docker/dockerfile:1
# A mixin image holds only the files it adds. They are layered onto the workload.
FROM scratch
COPY --chown=1000:1000 opencode.json /home/agent/.config/opencode/opencode.jsonc
