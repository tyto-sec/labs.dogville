FROM nginx:1.27-alpine

RUN apk add --no-cache git

COPY app/landing /var/www/landing
COPY app/landing-internal /tmp/internal
COPY scripts/build-landing-git.sh /usr/local/bin/build-landing-git.sh

RUN chmod +x /usr/local/bin/build-landing-git.sh \
 && /usr/local/bin/build-landing-git.sh \
 && rm -rf /tmp/internal

COPY app/nginx/site.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
