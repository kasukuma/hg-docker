# syntax=docker/dockerfile:1

FROM honeygain/honeygain:latest

# Debian-based official Honeygain image does not include Node.js by default.
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

ENV PORT=10000
EXPOSE 10000

COPY health.js /opt/peer/health.js
COPY entrypoint.sh /opt/peer/entrypoint.sh

RUN tr -d '\015' < /opt/peer/entrypoint.sh > /opt/peer/entrypoint.sh.lf \
    && mv /opt/peer/entrypoint.sh.lf /opt/peer/entrypoint.sh \
    && chmod 0755 /opt/peer/entrypoint.sh

USER appuser

ENTRYPOINT ["/bin/sh", "/opt/peer/entrypoint.sh"]
