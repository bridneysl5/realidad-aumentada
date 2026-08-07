# realidad-aumentada

Realidad aumentada sobre obra física: enfocas una imagen impresa con la cámara del
teléfono y encima se reproduce un video, alineado con la obra. Sin instalar ninguna
app, sin servidor y sin cuotas de escaneo.

## Qué hay aquí

| | |
|---|---|
| **`estudio-ar.html`** | La herramienta. Cargas imagen + video desde un formulario, se compilan los targets en el propio navegador y quedan en una biblioteca local. Un solo archivo, sin build. |
| **`visor-publico/index.html`** | Visor estático de una obra fija, para exponer al público con un código QR. |
| **`herramientas/`** | Scripts de codificación de video (FFmpeg) y servidor local de pruebas. |

Instrucciones completas en [LEEME.md](LEEME.md).

## Cómo funciona

Todo el procesamiento de visión por computador ocurre en el dispositivo del
espectador. El hosting solo entrega un archivo estático: no hay servidor de
aplicación, no hay base de datos y no hay costo por escaneo.

- **Rastreo:** [MindAR](https://github.com/hiukim/mind-ar-js) 1.2.5 (MIT)
- **Escena 3D:** [A-Frame](https://aframe.io) 1.4.2 sobre Three.js (MIT)
- **Almacenamiento:** IndexedDB en el propio navegador
- **Cámara:** `getUserMedia`, que exige HTTPS o `localhost`

## Limitación importante

La biblioteca de `estudio-ar.html` vive en el navegador de **un solo dispositivo**.
No se sincroniza entre equipos y no la ve nadie más. Para publicar una obra al
público se exporta su `.mind` y se monta en `visor-publico/`.

Conserva siempre los originales de imagen y video fuera del navegador: IndexedDB es
una caché, no un archivo.

## Licencia

MindAR y A-Frame son MIT. Los videos y su música deben ser de autoría propia o
contar con licencia.
