FROM maven:3.9-eclipse-temurin-21 AS maven-tools

FROM docker:29-cli AS docker-tools

FROM jenkins/inbound-agent:jdk21

USER root

# Maven
COPY --from=maven-tools /usr/share/maven/ /usr/share/maven/

ENV MAVEN_HOME=/usr/share/maven
ENV PATH="${MAVEN_HOME}/bin:${PATH}"

# Docker CLI
COPY --from=docker-tools /usr/local/bin/docker /usr/local/bin/docker

# Docker CLI plugins
COPY --from=docker-tools /usr/local/libexec/docker/cli-plugins/ /usr/local/libexec/docker/cli-plugins/

USER jenkins