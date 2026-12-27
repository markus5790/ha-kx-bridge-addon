FROM python:3.12-slim

ENV LANG=C.UTF-8 \
    PIP_ROOT_USER_ACTION=ignore \
    PIP_DISABLE_PIP_VERSION_CHECK=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    jq \
    iproute2 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN git clone https://gitea.it-drui.de/viewit/KX-Bridge-Release.git . \
    && pip install --no-cache-dir -r requirements.txt

COPY run.sh /run.sh
RUN chmod a+x /run.sh && \
    sed -i -e 's/\r$//' /run.sh

ENTRYPOINT ["/bin/sh", "/run.sh"]
