# 🎬 YouTube Downloader con Docker y yt-dlp

Una solución lista para producción, aislada y optimizada con **Docker** para descargar videos en formato **MP4** y extraer audio en **MP3** desde YouTube utilizando el potente motor **[yt-dlp](https://github.com/yt-dlp/yt-dlp/)**.

---

## 📌 ¿De qué trata este proyecto?

Este proyecto empaqueta en un contenedor Docker ligero todas las herramientas, librerías y configuraciones necesarias para descargar contenido multimedia sin necesidad de instalar Python, Node.js ni FFmpeg en tu sistema operativo anfitrión (_host_).

Cuenta con un script automatizado (`descargar`) que simplifica la interacción por consola, maneja errores comunes y se encarga de aplicar automáticamente cookies de sesión para evitar bloqueos y restricciones de YouTube.

---

## 🧠 ¿Qué tecnologías utiliza por debajo?

El contenedor está construido sobre **Alpine Linux** e integra las siguientes herramientas:

- **[yt-dlp](https://github.com/yt-dlp/yt-dlp/)**: El fork moderno, activo y líder de `youtube-dl`.
- **[FFmpeg](https://www.ffmpeg.org/)**: Motor de procesamiento multimedia encargado de unir las pistas de video y audio en máxima resolución y convertir audios a formato MP3 con metadatos.
- **[Node.js](https://nodejs.org/) & `yt-dlp-ejs`**: Runtime de JavaScript integrado que resuelve dinámicamente los algoritmos de descifrado y firmas (_n-sig challenges_) que YouTube impone a los reproductores web.
- **`curl-cffi`**: Librería de suplantación (_impersonation_) de navegadores que simula las huellas TLS reales de Google Chrome / Edge para evitar bloqueos por parte de Cloudflare y los filtros antibot de YouTube.
- **Docker & Docker Compose**: Garantizan un entorno reproducible, seguro y que corre con un usuario no-root (`appuser`) para proteger los permisos del sistema.

---

## 📁 Estructura del Proyecto

```text
youtube_downloader/
├── Dockerfile              # Definición de la imagen Docker optimizada
├── docker-compose.yml      # Configuración de servicios y volúmenes montados
├── descargar.sh            # Script ejecutable de descarga dentro del contenedor
├── .gitignore              # Ignora cookies y archivos multimedia descargados
├── cookies.txt             # (Opcional pero recomendado) Cookies de sesión de YouTube
├── img/                    # Capturas explicativas de la guía
├── mp3/                    # Carpeta local donde se guardan los audios MP3
└── videos/                 # Carpeta local donde se guardan los videos MP4
```

---

## 🚀 Guía de Instalación y Puesta en Marcha

### 1. Clonar el repositorio

```bash
git clone <URL_DE_TU_REPOSITORIO>
cd youtube_downloader
```

### 2. Crear las carpetas de destino y `cookies.txt`

Para que los archivos descargados persistan en tu máquina local y Docker no cree una carpeta vacía en lugar del archivo `cookies.txt`, crea en la raíz del proyecto `videos`, `mp3` y un `cookies.txt` inicial:

**En Linux / macOS / Git Bash:**

```bash
mkdir -p videos mp3 && touch cookies.txt
```

**En Windows (PowerShell):**

```powershell
mkdir videos, mp3 -Force | Out-Null; if (!(Test-Path cookies.txt)) { New-Item -ItemType File cookies.txt | Out-Null }
```

**En Windows (CMD):**

```cmd
mkdir videos
mkdir mp3
type nul >> cookies.txt
```

---

### 3. Configurar `cookies.txt` (Evitar Bloqueos y Error "Sign in to confirm you're not a bot") 🍪

YouTube cuenta con medidas antibot que pueden bloquear peticiones con errores `HTTP 429: Too Many Requests` o solicitar verificación humana (_"Sign in to confirm you’re not a bot"_). Para hacer un bypass seguro a estas restricciones:

1. Instala la extensión para navegadores basados en Chromium (Chrome, Brave, Edge, Opera):
   👉 **[Get cookies.txt LOCALLY (Chrome Web Store)](https://chromewebstore.google.com/detail/get-cookiestxt-locally/cclelndahbckbenkjhflpdbgdldlbecc)**
   ![Extension Cookies](img/extension-cookies.png)
2. Abre tu navegador, ingresa a **YouTube** con tu cuenta iniciada y **reproduce unos segundos de cualquier video**.
3. Haz clic en el icono de la extensión **Get cookies.txt LOCALLY** y pulsa en **Export All Cookies**.
   ![Export Cookies](img/export-cookies.png)
4. Guarda o mueve el archivo descargado a la raíz de este proyecto con el nombre exacto **`cookies.txt`**.
   ![Guardar Cookies](img/guardar-cookies.png)
5. ⚠️ **Importante:** **No cierres sesión (Log out)** en YouTube en el navegador tras exportar las cookies, ya que Google invalidaría inmediatamente los tokens de sesión exportados.

> 💡 _Nota: El script detectará automáticamente si `cookies.txt` está presente y lo utilizará de forma transparente._

---

### 4. Construir y levantar el contenedor

Ejecuta el siguiente comando para compilar la imagen y dejar el servicio corriendo en segundo plano:

```bash
docker compose up -d --build
```

> 📌 **Nota sobre el inicio automático:**
> Este comando solo es necesario ejecutarlo la **primera vez** (o cuando modifiques archivos del proyecto).
> Gracias a que el servicio tiene configurada la directiva `restart: always` en `docker-compose.yml`, el contenedor se levantará **automáticamente** cada vez que abras o inicies **Docker Desktop**.
> Si prefieres que no se inicie de forma automática, puedes cambiar ese parámetro en `docker-compose.yml` por `restart: "no"`.

---

## 💻 Guía de Uso

Puedes usar la herramienta de dos formas: mediante la terminal de tu máquina o directamente desde la interfaz gráfica de Docker Desktop.

### Opción 1: Desde la Terminal (Host)

Ejecuta el comando `descargar` usando `docker compose exec python`:

#### 🎥 Descargar Video en MP4

Descarga el video en la mejor calidad disponible y lo combina en un archivo `.mp4` dentro de la carpeta `videos/`:

```bash
docker compose exec python descargar "https://www.youtube.com/watch?v=VIDEO_ID"
```

_Ejemplo con un Short o Video:_

```bash
docker compose exec python descargar "https://www.youtube.com/shorts/sf-VQ1G5yK8"
```

---

#### 🎵 Descargar solo Audio en MP3

Usa la bandera `-a` para extraer el audio y convertirlo a formato `.mp3` dentro de la carpeta `mp3/`:

```bash
docker compose exec python descargar -a "https://www.youtube.com/watch?v=VIDEO_ID"
```

---

#### ❓ Ver Ayuda del Script

```bash
docker compose exec python descargar -h
```

---

### Opción 2: Desde la interfaz de Docker Desktop (Sin usar la terminal del host) 🐳

Si prefieres no usar la consola de comandos de tu sistema:

1. Abre **Docker Desktop** y dirígete a la sección **Containers**.
2. Haz clic sobre el contenedor **`youtube_downloader`** (o el servicio `python`):

   ![Paso 1 - Seleccionar contenedor en Docker Desktop](img/paso1.png)

3. Ve a la pestaña **Exec** (la terminal integrada del contenedor).
4. En esa terminal interactiva, puedes ejecutar directamente el comando sin necesidad de `docker compose exec`:

   ![Paso 2 - Terminal Exec en Docker Desktop](img/paso2.png)
   - **Para descargar video:**
     ```bash
     descargar "https://www.youtube.com/watch?v=VIDEO_ID"
     ```
   - **Para descargar solo audio en MP3:**
     ```bash
     descargar -a "https://www.youtube.com/watch?v=VIDEO_ID"
     ```

---

## 🛠️ Solución de Problemas Frecuentes

### 1. `WARNING: The provided YouTube account cookies are no longer valid... HTTP 403: Forbidden`

- **Causa:** Las cookies de YouTube expiraron o se cerró la sesión en el navegador.
- **Solución:** Vuelve a exportar un nuevo `cookies.txt` desde tu navegador siguiendo el [Paso 3](#3-configurar-cookiestxt-evitar-bloqueos-y-error-sign-in-to-confirm-youre-not-a-bot-) y reemplaza el archivo en la raíz del proyecto.

### 2. Error `Error solving n challenge` / `Requested format is not available` (actualizar `yt-dlp`)

- **Causa:** YouTube cambia su reproductor JS con frecuencia y la versión instalada de `yt-dlp` / `yt-dlp-ejs` quedó desactualizada. Un `docker compose up -d --build` normal reutiliza la caché de Docker y no vuelve a ejecutar `pip install`.
- **Solución:** Reconstruye invalidando solo la capa de `yt-dlp` (pasa cualquier valor nuevo en `YTDLP_CACHE_BUST`, por ejemplo la fecha de hoy) sin reinstalar `ffmpeg` ni `nodejs`:

```bash
docker compose build --build-arg YTDLP_CACHE_BUST=20261222
docker compose up -d
```

### 3. Cambios en el script `descargar.sh` o `Dockerfile`

Si realizas alguna modificación a los archivos del repositorio, reconstruye el contenedor para aplicar los cambios:

```bash
docker compose down
docker compose up -d --build
```

---

## 📄 Licencia

Este proyecto se distribuye bajo la licencia **MIT**. Siéntete libre de adaptarlo, compartirlo y mejorarlo para tu comunidad.
