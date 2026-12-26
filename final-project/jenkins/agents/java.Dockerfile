ARG DOCKER_CLI_IMAGE=docker:29-cli
ARG AWS_CLI_IMAGE=public.ecr.aws/aws-cli/aws-cli:2.44.8

FROM maven:3.9-eclipse-temurin-21 AS maven-tools

FROM ${DOCKER_CLI_IMAGE} AS docker-tools

FROM ${AWS_CLI_IMAGE} AS aws-tools

FROM jenkins/agent:jdk21

USER root

ARG DOCKER_GID

# Maven
COPY --from=maven-tools /usr/share/maven/ /usr/share/maven/

ENV MAVEN_HOME=/usr/share/maven
ENV PATH="${MAVEN_HOME}/bin:${PATH}"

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

# Maven cache directory
RUN mkdir -p /home/jenkins/.m2 \
    && chown -R jenkins:jenkins /home/jenkins/.m2

USER jenkins

RUN aws --version