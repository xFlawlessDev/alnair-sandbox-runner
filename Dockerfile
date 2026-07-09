FROM node:26-slim

LABEL org.opencontainers.image.title="Alnair Sandbox Runner"
LABEL org.opencontainers.image.description="Hardened runtime for Alnair skill sandbox execution"
LABEL org.opencontainers.image.source="https://github.com/xflawlessdev/alnair-sandbox-runner"

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PIP_DISABLE_PIP_VERSION_CHECK=1
ENV PIP_NO_CACHE_DIR=1
ENV NODE_PATH=/usr/local/lib/node_modules

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        coreutils \
        curl \
        git \
        jq \
        fonts-dejavu \
        pandoc \
        libreoffice \
        poppler-utils \
        python3 \
        python3-pandas \
        python3-pip \
        python3-venv \
        python3-openpyxl \
        tini \
        unzip \
    && rm -rf /var/lib/apt/lists/*

RUN ln -sf /usr/bin/python3 /usr/local/bin/python \
    && ln -sf /usr/bin/pip3 /usr/local/bin/pip

RUN python3 -m pip install --break-system-packages \
        "markitdown[pptx]" \
        Pillow

RUN npm install -g docx pptxgenjs \
    && npm cache clean --force

RUN mkdir -p /sandbox/package /sandbox/input /sandbox/output /sandbox/work /tmp \
    && chmod 1777 /tmp \
    && chmod 0777 /sandbox/output /sandbox/work

WORKDIR /sandbox

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["bash", "-lc", "echo 'Alnair sandbox runner image is ready.'"]
