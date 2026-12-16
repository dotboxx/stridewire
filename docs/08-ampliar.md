# 8. Ampliarlo: esto es solo el comienzo

La parte valiosa no es la app de calorías: es que **tu IA puede escribir en tu reloj y tu reloj puede pedirle cosas a tu IA**. Con eso puedes construir mucho más. Algunas ideas, de más fácil a más ambiciosa:

## Ideas

**Entrenador que se ajusta solo cada mañana**
Una tarea programada de Claude (o un cron en Vercel que llame a una IA) lee tu sueño, HRV y carga de entrenamiento, decide si hoy toca calidad o algo suave, y manda el entreno al reloj con una línea de por qué. Ya tienes todas las piezas: `enviar_entreno` + un conector de Garmin.

**Campo de datos durante la carrera**
Un *data field* de Connect IQ que muestre en vivo el objetivo del paso actual y un mensaje de tu coach ("vas 10 s rápido, suelta").

**Resumen del día en la muñeca**
Agenda, correos importantes, entregas o el estado de tus proyectos, resumidos por la IA en 3 líneas para un glance. Cuida qué datos pasan por el puente: guarda solo resúmenes.

**Preguntas rápidas desde el reloj**
Botones predefinidos en el reloj ("¿qué tengo hoy?", "¿cómo dormí?") que dejan una petición en el puente; una tarea de la IA la responde y el reloj muestra la respuesta minutos después. El reloj no tiene teclado, así que funciona con opciones fijas.

**Registrar desde el reloj**
"+1 vaso de agua" o "mi desayuno de siempre": el reloj hace `POST` al puente y la app de Claude lo importa al abrirse.

**Rutas**
Connect IQ también descarga `.GPX` como recorridos. Pide a la IA "una ruta de 8 km por el parque" y mándala igual que los entrenos.

**Otros deportes**
`lib/fit.js` usa `sport: "running"`. Cambiándolo tienes ciclismo (con objetivos de potencia), natación o fuerza.

**Varios usuarios**
Un token por persona, cada resumen en `usuarios/<id>/resumen.json` y un ajuste en el reloj para elegir el usuario. Así lo puedes compartir con tu equipo o tus alumnos.

## Construirlo con tu IA

Este repositorio se hizo conversando con una IA. Para ampliarlo, abre el proyecto en una IA que pueda leer y editar archivos (Claude Code, Codex, Cursor…) y empieza con algo como:

```
Lee README.md y docs/01-arquitectura.md para entender el proyecto.
Quiero agregar <tu idea>. Antes de escribir código, propón qué cambia en
el puente (puente/), en la app del reloj (reloj/) y en la app de Claude (app-claude/),
y cómo lo voy a probar. Mantén el estilo del código y no subas secretos.
```

Consejos que nos sirvieron:
- **Prueba el puente con `npm test`** antes de desplegar; agrega una prueba por cada herramienta nueva.
- **Compila el reloj a menudo** (`./reloj/build.sh`): Monkey C avisa de tipos en tiempo de compilación y los errores son claros.
- **El simulador no prueba todo**: las descargas `.FIT` y `exitTo` hay que probarlas en el reloj real.
- **Los esquemas de herramientas no pueden anidar más de 8 niveles** en los artifacts de Claude; si el coach deja de responder con un error así, aplana el esquema.
- Garmin limita el segundo plano a **una vez cada 15 minutos**: diseña pensando en eso.

## Contribuir
Issues y pull requests bienvenidos: relojes probados, traducciones, otros deportes, otras plataformas para el puente. Si construyes algo encima, cuéntalo.
