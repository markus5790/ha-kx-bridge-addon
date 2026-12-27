ARG BUILD_FROM
FROM ${BUILD_FROM}

ENV LANG=C.UTF-8

COPY run.sh /run.sh

# Entferne Windows-Zeilenumbrüche und setze Rechte
RUN chmod +x /run.sh && \
    sed -i -e 's/\r$//' /run.sh

# Verwende explizit /bin/sh als Shell-Executable
ENTRYPOINT ["/bin/sh", "/run.sh"]
