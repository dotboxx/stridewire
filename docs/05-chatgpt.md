# 5. Conectar ChatGPT

El puente es un servidor MCP estándar, así que ChatGPT puede usarlo como conector para **mandar entrenos al reloj** y **ver o guardar el resumen del día**. La app Vida Fit no corre en ChatGPT (usa funciones propias de Claude).

> Los menús de ChatGPT cambian seguido. Si algo no coincide, busca en su ayuda "conectores personalizados" o "MCP".

## 1. Activar los conectores personalizados
Los conectores MCP propios están disponibles en los planes de pago, en **Configuración → Conectores** (en algunos planes primero hay que activar el **modo desarrollador** en *Configuración avanzada*).

## 2. Crear el conector
1. **Crear** (o *Agregar conector personalizado*).
2. Nombre: **Puente Reloj**.
3. URL del servidor MCP: la de `puente/.conector.txt` (`https://<tu-puente>.vercel.app/mcp/<MCP_TOKEN>`).
4. Autenticación: **ninguna** (el token va en la URL). Acepta el aviso de conector no verificado: es tu propio servidor.

## 3. Usarlo
En un chat nuevo, activa el conector (botón **+** o el menú de herramientas) y pide:

> Usa Puente Reloj para mandarme al reloj un rodaje de 40 minutos para hoy: 10 min en Z1, 25 min en Z2 y 5 min caminando.

ChatGPT llamará `enviar_entreno`. En el reloj: Vida Fit → Entrenos → tócalo para descargarlo.

## Calorías en el reloj desde ChatGPT
No hay app de comida en ChatGPT, pero puedes pedirle que guarde tu día:

> Registré hoy 1650 kcal: 120 g de proteína, 170 de carbos y 55 de grasa. Mi meta es 2200 kcal, 140 P, 250 C, 65 G. Guárdalo en Puente Reloj con guardar_resumen usando este formato: {"fecha":"AAAA-MM-DD","comida":{"meta":…,"consumido":…,"restantes":…,"proteina":{"g":…,"meta":…},"carbos":{…},"grasa":{…}}}

Para algo automático en ChatGPT tendrías que construir una app con su Apps SDK que llame al mismo puente: ver [08-ampliar.md](08-ampliar.md).

## Instrucciones personalizadas útiles
Pega esto en las instrucciones de un Proyecto o GPT para que siempre sepa usar el puente:

```
Tengo un conector "Puente Reloj" que manda entrenos a mi reloj Garmin.
Cuando te pida un entreno de carrera, usa enviar_entreno con pasos estructurados:
tipo (calentamiento|carrera|recuperacion|descanso|enfriamiento|repetir), duración con min/seg/km/m,
objetivo con zona (1-5), fc [min,max] o ritmo ["m:ss","m:ss"]; series con tipo "repetir", veces y pasos.
Mis zonas: Z1 <125, Z2 125-140, Z3 140-155, Z4 155-170 (ajústalas).
Responde corto y dime en qué fecha quedó.
```
