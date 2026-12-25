ARG BUILD_FROM=ghcr.io/r0n9/camkeep:latest
FROM ${BUILD_FROM}

COPY run.sh /run.sh
COPY camkeep-tweaks.html /app/camkeep-tweaks.html
RUN chmod +x /run.sh

CMD ["/run.sh"]
