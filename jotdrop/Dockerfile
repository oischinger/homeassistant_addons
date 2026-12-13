FROM alpine:3.22 AS source

ARG JOTDROP_VERSION=v0.28.98

RUN apk add --no-cache ca-certificates curl tar
RUN mkdir -p /source \
    && curl -fsSL "https://github.com/Diexar-Labs/jotdrop/archive/refs/tags/${JOTDROP_VERSION}.tar.gz" -o /tmp/jotdrop.tar.gz \
    && tar -xzf /tmp/jotdrop.tar.gz --strip-components=1 -C /source

FROM node:24-alpine AS dependencies

WORKDIR /app
RUN npm init -y \
    && npm install --omit=dev hash-wasm@4.12.0 qrcode-generator@2.0.4 tesseract.js-core@7.0.0

FROM node:24-alpine

RUN apk add --no-cache nginx

WORKDIR /app
COPY --from=source /source/cloud /app/cloud
COPY --from=source /source/package.json /app/package.json
COPY --from=dependencies /app/node_modules /app/node_modules
RUN node -e "const fs=require('node:fs'); const file='/app/cloud/server.mjs'; const source=fs.readFileSync(file,'utf8'); const before=\"base-uri 'none'; frame-ancestors 'none'; form-action 'self'\"; if(source.split(before).length !== 2) throw new Error('Expected exactly one JotDrop web-app frame policy'); fs.writeFileSync(file, source.replace(before, \"base-uri 'none'; frame-ancestors 'self'; form-action 'self'\")); const htmlFile='/app/cloud/web/index.html'; const html=fs.readFileSync(htmlFile,'utf8'); const importMapPath='\"/vendor/hash-wasm.mjs\"'; if(html.split(importMapPath).length !== 2) throw new Error('Expected exactly one JotDrop hash-wasm import-map entry'); fs.writeFileSync(htmlFile, html.replace(importMapPath, '\"./vendor/hash-wasm.mjs\"'));"
COPY nginx-ingress.conf /etc/nginx/nginx-ingress.conf
COPY nginx-proxy-location.conf /etc/nginx/nginx-proxy-location.conf
COPY configure-nginx.js /configure-nginx.js
COPY run.sh /run.sh

RUN chmod a+x /run.sh \
    && touch /etc/nginx/direct-ssl.conf \
    && nginx -t -c /etc/nginx/nginx-ingress.conf

ENV JOTDROP_CLOUD_PORT=8787

EXPOSE 8099

ENTRYPOINT ["/run.sh"]
CMD ["node", "/app/cloud/server.mjs"]
