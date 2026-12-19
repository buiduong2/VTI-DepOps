FROM node:22-trixie-slim AS node-tools

FROM docker:29-cli AS docker-tools

FROM jenkins/inbound-agent:jdk21

USER root

# Node.js and NPM
COPY --from=node-tools /usr/local/bin/node /usr/local/bin/node
COPY --from=node-tools /usr/local/lib/node_modules/ /usr/local/lib/node_modules/

RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# Docker CLI
COPY --from=docker-tools /usr/local/bin/docker /usr/local/bin/docker

# Docker CLI plugins
COPY --from=docker-tools /usr/local/libexec/docker/cli-plugins/ /usr/local/libexec/docker/cli-plugins/

USER jenkins