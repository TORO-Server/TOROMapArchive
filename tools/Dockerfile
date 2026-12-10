FROM ubuntu:24.04
LABEL org.opencontainers.image.source=https://github.com/TORO-Server/TOROMapArchive
RUN apt-get update \
 && apt-get install -y --no-install-recommends gnucobol imagemagick \
 && rm -rf /var/lib/apt/lists/*
