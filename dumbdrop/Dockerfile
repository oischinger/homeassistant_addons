FROM dumbwareio/dumbdrop:latest

RUN apk add --no-cache nginx

COPY nginx-ingress.conf /etc/nginx/nginx-ingress.conf
COPY run.sh /run.sh
RUN chmod +x /run.sh
RUN nginx -t -c /etc/nginx/nginx-ingress.conf

ENTRYPOINT ["/run.sh"]
CMD ["npm", "start"]
