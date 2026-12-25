ARG BUILD_FROM=ghcr.io/r0n9/camkeep:latest
FROM ${BUILD_FROM}

COPY run.sh /run.sh
RUN chmod +x /run.sh

CMD ["/run.sh"]
