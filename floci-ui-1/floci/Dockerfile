FROM floci/floci:latest-compat

USER root

ARG KUBECTL_VERSION=v1.31.14
ARG ISTIO_VERSION=1.27.3

RUN microdnf install -y \
        tar \
        gzip \
    && microdnf clean all

# kubectl
RUN curl -fsSL \
        "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl" \
        -o /usr/local/bin/kubectl \
    && chmod +x /usr/local/bin/kubectl \
    && kubectl version --client

# istioctl
RUN curl -fsSL \
        "https://istio.io/downloadIstio" \
        | ISTIO_VERSION=${ISTIO_VERSION} sh - \
    && mv "istio-${ISTIO_VERSION}/bin/istioctl" /usr/local/bin/istioctl \
    && chmod +x /usr/local/bin/istioctl \
    && rm -rf "istio-${ISTIO_VERSION}" \
    && istioctl version --remote=false

# Docker CLI
RUN curl -fsSL \
        "https://download.docker.com/linux/static/stable/x86_64/docker-27.5.1.tgz" \
        | tar -xz -C /tmp \
    && mv /tmp/docker/docker /usr/local/bin/docker \
    && rm -rf /tmp/docker \
    && docker --version

USER 0:0