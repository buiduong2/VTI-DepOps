ARG DOCKER_CLI_IMAGE=docker:29-cli
ARG AWS_CLI_IMAGE=public.ecr.aws/aws-cli/aws-cli:2.44.8

FROM node:22-trixie-slim AS node-tools

FROM ${DOCKER_CLI_IMAGE} AS docker-tools

FROM ${AWS_CLI_IMAGE} AS aws-tools

FROM jenkins/agent:jdk21

USER root

ARG DOCKER_GID

# Node.js and npm
COPY --from=node-tools /usr/local/bin/node /usr/local/bin/node
COPY --from=node-tools /usr/local/lib/node_modules/ /usr/local/lib/node_modules/

RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# Docker CLI and plugins
COPY --from=docker-tools /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker-tools /usr/local/libexec/docker/cli-plugins/ /usr/local/libexec/docker/cli-plugins/

# AWS CLI
COPY --from=aws-tools /usr/local/aws-cli/ /usr/local/aws-cli/

RUN ln -s /usr/local/aws-cli/v2/current/bin/aws /usr/local/bin/aws

# Docker socket permissions
RUN test -n "${DOCKER_GID}" \
    && if ! getent group "${DOCKER_GID}" > /dev/null; then \
        groupadd --gid "${DOCKER_GID}" docker-host; \
    fi \
    && usermod -aG "${DOCKER_GID}" jenkins

RUN mkdir -p /home/jenkins/.npm \
    && chown jenkins:jenkins /home/jenkins/.npm

USER jenkins

RUN aws --version