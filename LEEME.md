# Estudio AR

Realidad aumentada sobre obra física: enfocas una imagen con la cámara y encima se
reproduce un video. Sin app, sin servidor, sin cuotas de escaneo.

```
REALIDAD AUMENTADA 2/
├── index.html           ← LA APLICACIÓN. Un solo archivo. Es lo que publicas.
├── visor-publico/
│   └── index.html         visor estático, para exponer una obra al público (v1.0)
├── herramientas/
│   ├── codificar-video.ps1         MP4 compatible + te calcula el videoAspect
│   ├── codificar-transparente.ps1  video con fondo transparente (máscara lateral)
│   ├── servidor-local.ps1          servidor de pruebas
│   └── video-de-prueba.mp4         barras 16:9, para probar el circuito
├── pruebas/               imágenes y videos de prueba (no publicar)
└── LEEME.md
```

---

## Los dos lados: tu admin y el link de tus clientes

Esto es lo más importante de entender.

| | **Admin** (`index.html`) | **Link del cliente** (lo genera el admin) |
|---|---|---|
| Quién entra | Solo tú | Cualquiera con el link o el QR |
| Qué hace | Cargas obras, videos y publicas | Solo escanea y ve el video |
| Puede subir cosas | Sí | **No.** No hay formulario ni biblioteca |
| Dónde vive el contenido | IndexedDB de tu navegador | Archivos en el hosting |
| Créditos abajo | No | *hecho con amor ♥ por momentos365.com* |

**El link del admin no se comparte con clientes.** Si se lo mandas, verán "biblioteca
vacía": tu biblioteca vive en el navegador de tu teléfono y no viaja a ningún lado.

### Es UN solo link para todas las obras

El paquete que genera el botón **Publicar** lleva todas las obras juntas. El visor
reconoce cuál está enfocando el cliente y reproduce el video que corresponde. No
necesitas un link por cliente ni un sitio por obra.

```
+ Nueva obra  ──▶  se guarda y compila en tu teléfono
                        │
                   [ Publicar ]
                        │
                   ar-publico.zip   (visor + todas las obras + todos los videos)
                        │
              arrastrar a app.netlify.com/drop
                        │
                   UNA URL  ──▶  QR  ──▶  tus clientes
```

### Cómo publicar

1. En el admin, pulsa **Publicar** (arriba a la derecha). Descarga `ar-publico.zip`.
2. Entra a `app.netlify.com/drop` y arrastra el **.zip** tal cual, sin descomprimir.
3. Te da una URL. Esa es la que compartes, o conviertes en código QR.

### Cuando agregues una obra nueva

Vuelve a pulsar **Publicar** y sube el paquete nuevo **al mismo sitio de Netlify**
(Deploys → arrastrar ahí), no a uno nuevo. Así el link de siempre sigue funcionando y
los QR ya impresos no se rompen.

Si creas un sitio nuevo cada vez, cada uno tendrá su propia URL y los QR viejos
apuntarán a la versión antigua.

### Sobre `visor-publico/`

Es una plantilla de una sola obra, editable a mano, para casos especiales donde
quieras control total del HTML. Para el uso normal no la necesitas: el botón
**Publicar** genera todo solo.

---

## Uso de `index.html`

### Publicar

**Netlify Drop** es lo más rápido: entra en `app.netlify.com/drop`, arrastra la carpeta
completa, y tienes HTTPS en 30 segundos. **Cloudflare Pages** si prefieres ancho de
banda ilimitado.

La aplicación se llama `index.html` precisamente para que el sitio funcione en la raíz.
Si le cambias el nombre, la URL principal dará **404** y habrá que entrar por
`/nombre-que-le-pusiste.html`.

Abrirlo con doble clic sirve para cargar obras, pero **no abre la cámara**:
`getUserMedia` exige HTTPS o `localhost`.

### Decide el dominio ANTES de cargar contenido

El almacenamiento va atado al origen exacto. Pasar de `proyecto.pages.dev` a
`ar.tudominio.com` **deja atrás toda la biblioteca**: para el navegador son sitios
distintos. No hay migración.

### Cargar una obra

`+ Nueva obra` → imagen → video → modo de encuadre → guardar. Al guardar se analiza la
imagen y se recompila la biblioteca entera; con dos obras tarda unos 40 segundos en un
equipo de escritorio, bastante más en un teléfono de gama baja.

El `TARGET NN` de cada tarjeta es el índice real dentro del `.mind`. Si alguna vez una
obra reprodujera el video de otra, ese número es por donde se empieza a mirar.

### Modo de encuadre

| Modo | Qué hace | Cuándo |
|---|---|---|
| **Cubrir la obra** | El plano toma la proporción de la imagen; el video se estira a los bordes exactos | El video es una animación de la propia obra |
| **Proporción del video** | El plano conserva la forma del video; puede sobresalir | El video es una pieza independiente |

Para que «cubrir la obra» quede bien, exporta el video con la misma proporción de la
imagen. Obra cuadrada, video cuadrado.

### Cuánto espacio hay

Dos límites distintos, que conviene no mezclar:

| | Límite | Qué significa |
|---|---|---|
| **Tu biblioteca** (admin) | Lo que dé tu navegador | En tu teléfono ronda los 2.8 GB. Con videos de 8 MB son unas 300 obras. No es la restricción real. |
| **El sitio de Netlify** | 100 GB de tráfico al mes (plan gratuito) | Con videos de 6 MB, unas 16 000 visualizaciones mensuales. |

Traducido: si un cliente enseña su obra a 50 personas, son 300 MB. Necesitarías más de
300 clientes activos al mes para acercarte al límite.

Si algún día te quedas corto, **Cloudflare Pages** da tráfico ilimitado en el plan
gratuito y se usa igual. Verifica los límites vigentes al momento de contratar, que
estos planes cambian.

Lo que sí crece es el **tamaño del paquete**: todas las obras van en el mismo ZIP. Con
50 obras de 8 MB serían 400 MB por subida. Cuando llegues ahí, toca pasar al backend
con sincronización (§12.2 del documento técnico) o dividir en varios sitios.

### Lo que hay que entender del almacenamiento

**La biblioteca vive en el navegador de un solo dispositivo.** Lo que cargues en la
laptop no aparece en el celular. Lo que cargues en Chrome no aparece en Safari. Nadie
más la ve desde su teléfono. Es el precio de no tener servidor.

Lo práctico: **haz todo desde el mismo teléfono**, cargar y escanear.

**Safari borra el almacenamiento de sitios tras 7 días sin visitas.** La aplicación ya
pide `navigator.storage.persist()`, pero eso no siempre se concede. La protección de
verdad es **agregar la página a la pantalla de inicio** (Compartir → Añadir a inicio):
las apps web instaladas quedan exentas de esa purga. Diez segundos.

Y en cualquier caso: **guarda las imágenes y los videos originales fuera del
navegador.** Esto no es un archivo, es una caché. Si el usuario borra los datos del
navegador, la biblioteca se va sin avisar.

---

## Preparar el video

La app acepta cualquier video que el navegador decodifique, pero conviene normalizarlo:

```bash
powershell -ExecutionPolicy Bypass -File "herramientas/codificar-video.ps1" -Entrada "C:\ruta\video.mov"
```

H.264 / `yuv420p` / `faststart`, que es lo único que reproduce igual en iPhone y
Android. Si el video no se ve en iPhone, casi siempre es el `pix_fmt`.

Sin audio (`-SinAudio`) evitas de paso todas las restricciones de reproducción
automática.

## Preparar la imagen

El motor no reconoce «la imagen»: extrae esquinas y cambios bruscos de contraste.
Importa la textura, no que sea bonita.

- Contraste alto, detalle denso e **irregular** por toda la superficie
- Asimétrica. Los mandalas y las cuadrículas son el peor caso
- Detalle que llegue cerca de los bordes, no solo al centro
- Degradados, cielos y fondos planos no dan puntos de rastreo
- Acabado **mate**: vidrio, barniz o plastificado rompen el seguimiento
- Impresa a **15 cm** mínimo en el lado menor

El color da igual: el algoritmo trabaja en escala de grises. Dos obras que solo se
distinguen por color se confunden entre sí.

---

## Probar en local

```bash
powershell -ExecutionPolicy Bypass -File "herramientas/servidor-local.ps1"
```

`http://localhost:8000`. `localhost` cuenta como contexto seguro, así
que la cámara funciona sin HTTPS.

Para probar desde el teléfono en la misma red esto **no** basta: la IP local va por
HTTP plano y el móvil bloquea la cámara. Publica en Netlify Drop.

## Antes de exponer al público

En dispositivo real, nunca solo en el escritorio:

- [ ] Detecta la obra en menos de 2 segundos
- [ ] Con luz de galería (cálida y baja) y con luz de día
- [ ] A 30 cm, 1 m y 2 m; en ángulo de 30° y 45°
- [ ] Con dos obras, **cada una reproduce su propio video** (la prueba crítica)
- [ ] El video queda alineado con los bordes de la obra
- [ ] El audio suena tras pulsar *Iniciar*
- [ ] Cinco minutos seguidos sin recarga ni calentamiento excesivo
- [ ] Sin falsos positivos sobre otras superficies
- [ ] Probado en iPhone/Safari, Android gama media y Android gama baja

---

## Problemas frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| Pantalla negra, no abre la cámara | No es HTTPS | Publicar en hosting con certificado |
| **Todo negro pero el video sí aparece sobre la obra** | El fondo opaco de `body` tapa la cámara | Ya corregido: en modo AR `body` va transparente y el fondo se pone en `html` |
| «Sin acceso a la cámara» y no vuelve a preguntar | Rechazo previo | Restablecer el permiso en ajustes del navegador |
| No abre la cámara desde Instagram | Navegador incrustado | La app lo detecta y avisa; hay que abrir en Safari/Chrome |
| **Una obra reproduce el video de otra** | Desajuste entre `order` y el `.mind` | Eliminar y volver a agregar la obra |
| El video no reproduce en iPhone | `pix_fmt` distinto de `yuv420p` | Reencodar con `codificar-video.ps1` |
| Se ve pero sin sonido | Bloqueo de autoplay | Hay que entrar por *Iniciar*, no por URL directa |
| No reconoce la obra | Pocos puntos, poca luz o reflejos | Cambiar imagen o iluminación |
| El video tiembla | Rastreo inestable | Bajar `filterBeta` a 0.001 |
| El video parpadea | Pérdidas momentáneas | Subir `missTolerance` a 15–20 |
| La compilación tarda muchísimo | Dispositivo lento | Normal; ~20 s por imagen en gama baja |
| **Se queda clavado en 2 %** | El navegador no tiene WebGL | Configuración → Sistema → activar aceleración de gráficos, y reiniciar el navegador. En Brave, bajar además el escudo del sitio |
| «El análisis se quedó parado» | La GPU se degrada tras muchas compilaciones seguidas | Recargar la página (o cerrar y abrir la pestaña) y reintentar |
| «No se pudo leer ese video» | Códec no soportado (HEVC, ProRes, AVI) | Reencodar a H.264 |
| La biblioteca desapareció | Purga de Safari a los 7 días | Agregar a pantalla de inicio; recargar desde los originales |
| Cambié de dominio y perdí todo | El almacenamiento va atado al origen | Definir el dominio antes de cargar contenido |

Los parámetros de ajuste fino (`filterBeta`, `missTolerance`, `MAX_COMPILE_SIZE`) están
en `startAR()` y en la constante del mismo nombre, arriba del script.

---

## Video con fondo transparente

No existe un formato con canal alfa que funcione en iOS y Android a la vez. La salida
es un MP4 del doble de ancho: color a la izquierda, máscara en blanco y negro a la
derecha, recombinadas por un shader.

```bash
powershell -ExecutionPolicy Bypass -File "herramientas/codificar-transparente.ps1" -Entrada "video_alfa.mov"
```

El shader está implementado en `visor-publico/index.html` (opción `transparent: true`),
**no** en `index.html`, que solo maneja video opaco.

Antes de meterte en esto: si el video cubre exactamente la obra completa, no necesitas
transparencia.

---

## Correcciones aplicadas al código

`index.html` viene del documento técnico v2.0, con estos arreglos verificados en
navegador:

1. **El compilador nunca cargaba.** `mindar-image.prod.js` de la 1.2.5 es un módulo ES,
   no un bundle clásico; cargado con `<script src>` normal no define `window.MINDAR` y
   guardar cualquier obra fallaba con «Cannot read properties of undefined». Ahora se
   carga con `type="module"` y se comprueba antes de usarlo.
2. **`maxTrack`.** Vale 1 por defecto, así que solo se reconocía una obra a la vez pese
   a la biblioteca completa. Ahora se fija según el número de obras.
3. **Cámara denegada sin mensaje.** `start()` de MindAR resuelve igual cuando el
   permiso se rechaza; avisa por el evento `arError`. El `try/catch` original era código
   muerto y el usuario se quedaba con pantalla negra. Ahora se escucha `arError`.
4. **Desbloqueo de audio en iOS.** Los `play()` iban en serie con `await`; tras el
   primero se pierde el contexto del gesto del usuario y el resto de videos quedaban
   mudos. Ahora se lanzan todos de forma síncrona.
5. **Pantalla de progreso colgada.** Un fallo al recompilar tras eliminar una obra
   dejaba el overlay puesto para siempre.
6. **`renderer` con comas** en vez de `;`: A-Frame ignoraba `physicallyCorrectLights`.
7. **Elegir el mismo archivo dos veces** no disparaba `change` (faltaba limpiar el
   `value` del input).
8. Añadidos: aviso de HTTPS y de navegador incrustado antes de pedir la cámara, y
   `navigator.storage.persist()` al arrancar.

Licencias: MindAR y A-Frame son MIT, uso comercial sin atribución visible. El video y su
música deben ser de autoría propia o con licencia.
