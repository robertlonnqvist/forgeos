ARG FEDORA_VERSION=45
FROM quay.io/fedora/fedora-silverblue:${FEDORA_VERSION}

ARG FEDORA_VERSION
ARG IMAGE_REVISION
LABEL org.opencontainers.image.title="forgeos" \
      org.opencontainers.image.description="Custom Fedora Silverblue / bootc image" \
      org.opencontainers.image.source="https://github.com/robertlonnqvist/forgeos" \
      org.opencontainers.image.revision="${IMAGE_REVISION}"

COPY system_files/ /
COPY build_files/install.sh /install.sh
RUN /install.sh && rm -f /install.sh

RUN bootc container lint
