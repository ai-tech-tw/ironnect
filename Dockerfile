FROM debian:stable-slim AS builder

ARG LLAMAFILE_VERSION=0.10.7
ARG MODEL_URL=https://ncurl.xyz/s/SGi_ypqHR

ENV LLAMAFILE_VERSION=${LLAMAFILE_VERSION}
ENV MODEL_URL=${MODEL_URL}

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

COPY .args download_model.sh build_llamafile.sh ./
RUN chmod +x download_model.sh build_llamafile.sh \
    && sh ./build_llamafile.sh

FROM caddy:2-alpine AS caddy

FROM debian:stable-slim

ENV APP_HOST=0.0.0.0
ENV APP_PORT=8000
ENV LLAMAFILE_PORT=8080
ENV LLAMAFILE_PATH=/workplace/gemma-3-270m-it-Q4_K_M.llamafile
ENV CADDYFILE_PATH=/workplace/Caddyfile
ENV IRONNECT_TRIAL_PASSPHRASE=zr3Pjc68z4bOtw==

RUN groupadd -g 3000 recv \
    && useradd -u 3000 -g 3000 -m recv \
    && mkdir -p /workplace

WORKDIR /workplace

COPY --from=caddy /usr/bin/caddy /usr/local/bin/caddy
COPY --from=builder /build/dist/gemma-3-270m-it-Q4_K_M.llamafile /workplace/gemma-3-270m-it-Q4_K_M.llamafile
COPY Caddyfile /workplace/Caddyfile
COPY startup.sh /workplace/startup.sh

RUN chmod +x /workplace/gemma-3-270m-it-Q4_K_M.llamafile /workplace/startup.sh \
    && chown -R 3000:3000 /home/recv /workplace

USER 3000

EXPOSE 8000

CMD ["sh", "/workplace/startup.sh"]
