FROM python:3.13-alpine3.21

# Instalar dependencias del sistema (ffmpeg y nodejs para soporte JS de yt-dlp)
RUN apk add --no-cache \
    ffmpeg \
    nodejs \
    ca-certificates

# Invalidar caché solo desde esta capa al actualizar yt-dlp (--build-arg YTDLP_CACHE_BUST=...)
ARG YTDLP_CACHE_BUST=1

# Instalar yt-dlp con dependencias recomendadas e impersonación de navegador
# Repo de github https://github.com/yt-dlp/yt-dlp/
RUN pip install --no-cache-dir "yt-dlp[default,curl-cffi]"

# Configurar yt-dlp globalmente para usar Node.js como runtime de JS
RUN mkdir -p /etc && \
    printf -- "--js-runtimes node\n--remote-components ejs:github\n" > /etc/yt-dlp.conf

# Copiar e instalar el script descargar (normalizar saltos de línea)
COPY descargar.sh /tmp/descargar
RUN sed 's/\r$//' /tmp/descargar > /usr/local/bin/descargar && \
    chmod +x /usr/local/bin/descargar && \
    rm /tmp/descargar

# Configurar directorio de trabajo y crear carpetas de salida
WORKDIR /app
RUN mkdir -p /app/videos /app/mp3

# Crear usuario y grupo no root y asignar permisos
RUN addgroup -S appgroup && adduser -S appuser -G appgroup && \
    chown -R appuser:appgroup /app

# Cambiar al usuario no root
USER appuser

