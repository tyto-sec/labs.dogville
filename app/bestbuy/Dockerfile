FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update \
 && apt-get install -y --no-install-recommends nfs-common \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY app/bestbuy/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app/bestbuy/ .

# Flags do desafio.
COPY files/flags/user.txt /home/www-data/user.txt
COPY files/flags/root.txt /root/flag.txt
RUN mkdir -p /home/www-data \
 && chown -R www-data:www-data /home/www-data \
 && chmod 640 /home/www-data/user.txt \
 && chmod 600 /root/flag.txt

RUN chmod +x /app/entrypoint.sh

EXPOSE 5001
ENTRYPOINT ["/app/entrypoint.sh"]
