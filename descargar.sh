#!/bin/sh
set -euo pipefail

usage() {
  cat <<EOF
Uso: descargar [-a] URL

Opciones:
  -a    Descargar audio en MP3 (usa: yt-dlp -x --audio-format mp3)

Ejemplos:
  descargar https://www.youtube.com/shorts/sf-VQ1G5yK8
  descargar -a https://www.youtube.com/watch?v=dQw4w9WgXcQ

Nota: Las opciones deben ir antes de la URL.
EOF
}

# Ayuda rápida
if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

# Verificar dependencia
if ! command -v yt-dlp >/dev/null 2>&1; then
  echo "Error: yt-dlp no está instalado o no está en el PATH." >&2
  echo "Instálalo primero: https://github.com/yt-dlp/yt-dlp" >&2
  exit 1
fi

audio=false
while getopts ":a" opt; do
  case "$opt" in
    a) audio=true ;;
    *) usage; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

if [ $# -ne 1 ]; then
  usage
  exit 2
fi

url="$1"

echo "Iniciando descarga de: $url"

# Función para manejar errores
handle_download_error() {
  exit_code=$1
  echo "" >&2
  echo "❌ Error en la descarga (código: $exit_code)" >&2

  case $exit_code in
    1)
      echo "💡 Error general de yt-dlp. Posibles causas:" >&2
      echo "   - Video no disponible o privado" >&2
      echo "   - URL inválida" >&2
      echo "   - Restricciones geográficas" >&2
      ;;
    2)
      echo "💡 Error de red o servidor. Posibles causas:" >&2
      echo "   - 403 Forbidden - Video bloqueado" >&2
      echo "   - Problemas de conectividad" >&2
      echo "   - Servidor no disponible" >&2
      ;;
    *)
      echo "💡 Error desconocido. Revisa la URL y tu conexión." >&2
      ;;
  esac

  echo "" >&2
  echo "🔍 Para más detalles o probar con cookies manualmente, ejecuta:" >&2
  if $audio; then
    echo "   yt-dlp --cookies /tmp/cookies.txt -x --audio-format mp3 \"$url\"" >&2
  else
    echo "   yt-dlp --cookies /tmp/cookies.txt --merge-output-format mp4 \"$url\"" >&2
  fi

  exit $exit_code
}

# Determinar directorio base de salida (/app dentro del contenedor, directorio actual fuera)
BASE_DIR="."
if [ -d "/app/videos" ] && [ -d "/app/mp3" ]; then
  BASE_DIR="/app"
fi

# Detectar si existe un archivo de cookies no vacío y copiar a /tmp (permite escritura a yt-dlp)
set --
if [ -d "/app/cookies.txt" ]; then
  echo "⚠️  Aviso: /app/cookies.txt es un directorio, no un archivo." >&2
  echo "   Esto ocurre si levantaste Docker antes de crear cookies.txt." >&2
  echo "   Elimina la carpeta cookies.txt, crea el archivo y reinicia el contenedor." >&2
elif [ -f "/app/cookies.txt" ] && [ -s "/app/cookies.txt" ]; then
  echo "🍪 Archivo de cookies detectado (/app/cookies.txt)"
  cp /app/cookies.txt /tmp/cookies.txt
  set -- --cookies /tmp/cookies.txt
elif [ -f "cookies.txt" ] && [ -s "cookies.txt" ]; then
  echo "🍪 Archivo de cookies detectado (cookies.txt)"
  cp cookies.txt /tmp/cookies.txt
  set -- --cookies /tmp/cookies.txt
fi

# Ejecutar descarga capturando el código de salida real
exit_code=0
if $audio; then
  echo "🎵 Descargando audio en formato MP3..."
  yt-dlp "$@" -x --audio-format mp3 -o "${BASE_DIR}/mp3/%(title)s.%(ext)s" "$url" || exit_code=$?
  [ "$exit_code" -eq 0 ] || handle_download_error "$exit_code"
  echo "✅ Audio descargado exitosamente en la carpeta 'mp3/'"
else
  echo "🎬 Descargando video en formato MP4..."
  yt-dlp "$@" --merge-output-format mp4 -o "${BASE_DIR}/videos/%(title)s.%(ext)s" "$url" || exit_code=$?
  [ "$exit_code" -eq 0 ] || handle_download_error "$exit_code"
  echo "✅ Video descargado exitosamente en la carpeta 'videos/'"
fi
