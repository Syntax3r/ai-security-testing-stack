FROM node:22-bookworm-slim AS node-runtime
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git tmux python3 python3-pip \
    iproute2 dnsutils jq nmap bash \
    && rm -rf /var/lib/apt/lists/*
COPY --from=node-runtime /usr/local/bin/node /usr/local/bin/node
COPY --from=node-runtime /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
RUN npm install -g @openai/codex @anthropic-ai/claude-code \
    && if getent passwd 1000 >/dev/null; then \
         usermod -l hunter -d /home/hunter -m "$(getent passwd 1000 | cut -d: -f1)"; \
       else \
         useradd --create-home --shell /bin/bash --uid 1000 hunter; \
       fi
USER hunter
ENV HOME=/home/hunter PATH=/home/hunter/.local/bin:/home/hunter/.npm-global/bin:$PATH
WORKDIR /home/hunter/workspace
CMD ["/bin/bash"]
