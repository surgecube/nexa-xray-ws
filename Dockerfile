FROM alpine:3.20 AS builder
RUN apk add --no-cache ca-certificates curl unzip upx \
    && curl -fsSL -o /tmp/xray.zip \
       https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip \
    && unzip -o /tmp/xray.zip -d /usr/local/bin xray \
    && chmod +x /usr/local/bin/xray \
    && (upx --best --lzma /usr/local/bin/xray || true)

FROM alpine:3.20
RUN apk add --no-cache ca-certificates nginx \
    && mkdir -p /run/nginx /var/www/html
COPY --from=builder /usr/local/bin/xray /usr/local/bin/xray
COPY index.html /var/www/html/index.html
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh /usr/local/bin/xray
ENV PORT=8080
EXPOSE 8080
CMD ["/entrypoint.sh"]
