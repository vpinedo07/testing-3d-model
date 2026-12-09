# Excavadora IoT — Gemelo digital DEMO

Aplicación 3D basada en las piezas exportadas del archivo original `excavadora.scad` (unidades mm; X hacia delante, Y hacia izquierda, Z hacia arriba). Three.js 0.170.0 y sus complementos se cargan mediante CDN; se necesita Internet y un navegador con WebGL 2.

## Ejecutar en Windows

1. Descomprime el ZIP.
2. Abre la carpeta en Visual Studio Code.
3. En una terminal, ejecuta `python -m http.server 8000` (o `py -m http.server 8000`).
4. Abre http://localhost:8000. También puedes usar Live Server sobre index.html.
5. Mantén presionados los botones para mover, suelta para parar, o selecciona una de las cuatro demostraciones. STOP interrumpe inmediatamente la animación.

También se puede publicar la carpeta en GitHub Pages con index.html en la raíz. No se necesitan claves ni backend.

## Archivos

- index.html: interfaz web.
- styles.css: estilos responsivos.
- app.js: geometría, cinemática, control manual y secuencias.
- excavadora.scad: fuente original sin modificaciones.
- models/: diez piezas STL binarias obtenidas de OpenSCAD. El visor carga ocho piezas del ensamble y reconstruye los pistones dinámicamente con cilindros para que sigan los anclajes originales.

## Controles

W/S avanzar/retroceder; A/D giro; Q/E plataforma; R/F brazo principal; T/G brazo secundario; Y/H cucharón; espacio STOP (cuando el foco no está en un control). También puedes usar los botones y la pantalla táctil. Arrastra el visor para orbitar, usa la rueda para zoom.

## Alcance

Simulación local: no accede a AWS, WSS ni ESP8266. Las dimensiones son las del modelo SCAD previo, no medidas verificadas de la excavadora física. No incluye detección de colisiones; los límites son ilustrativos. STL no guarda colores ni jerarquías; se reconstruyen en Three.js. Las orugas tienen marcadores de movimiento visual y la geometría base permanece estática respecto al chasis. Los pistones se recrean entre los puntos de anclaje. No hay telemetría física. Las pruebas físicas o la integración de APIs quedan fuera de esta versión.

## Foco de plataforma
Pulsa Encender foco / Apagar foco. La lente emisiva y la iluminación localizada giran con la plataforma. STOP detiene movimientos pero conserva el estado del foco; Restablecer excavadora lo apaga. Es simulación local, sin comandos físicos. El anclaje estimado es (-34,-30,42) mm respecto a la plataforma; si cambias foco_x/y/z en SCAD, ajusta también group(platform,...) en app.js. La variable foco_encendido cambia el color de la lente en la vista previa de OpenSCAD.

## Audio
Activa sonido con el botón (requisito de interacción del navegador). Audio procedural Web Audio: motor, orugas, hidráulicos y alarma de reversa intermitente. Volumen independiente. Se silencia al detenerse, alcanzar límites sin movimiento o perder foco. No son grabaciones reales.

Actualización mate: suelo de estudio claro, microrelieve procedural, cucharón negro y cristales semitransparentes por clasificación geométrica de triángulos STL. Conservar los STL HD propios. La clasificación depende de las coordenadas originales de cabina. No se ha probado visualmente en WebGL.

ARENA: cuadrícula de 50 mm del modelo, patio procedural, pestañas sin scroll de página. Giroscopio local: HTTPS, teléfono vertical, activar y calibrar; STOP, controles manuales y DEMO desactivan sensor. No controla hardware ni otro navegador.

## Guía de gestos
Los 12 movimientos están distribuidos en tres modos. La guía dinámica indica las cuatro inclinaciones del modo activo; el botón Ver los 12 movimientos abre la tabla completa y detiene el sensor. Foco y sonido permanecen visibles en todas las pestañas. Calibrar en vertical; adelante significa alejar la parte superior del teléfono.

## Modo integral experimental
HTTPS, teléfono vertical, calibrar. Orientación para traslación y plataforma; aceleración lineal para impulsos de articulaciones. Dos/tres sacudidas para foco/audio. No mide desplazamiento absoluto. Los permisos, signos y umbrales requieren prueba física.

Sacudidas direccionales: arriba/abajo brazo, izquierda/derecha cucharón, adelante/atrás balancín. Pulso de 500 ms y bloqueo de 650 ms. Sacudidas fuertes diagonales reservadas para foco/audio. Umbrales experimentales.
