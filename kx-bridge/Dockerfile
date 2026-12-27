FROM python:3.12-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    jq \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Klont das Gitea-Repository beim Bauen des Containers
RUN git clone --depth 1 https://gitea.it-drui.de/viewit/KX-Bridge-Release.git . \
    && pip install --no-cache-dir -r requirements.txt

COPY run.sh /run.sh
RUN chmod a+x /run.sh

CMD [ "/run.sh" ]
