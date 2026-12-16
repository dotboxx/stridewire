# 3. La app en tu reloj

[English](../03-garmin-watch.md) · **Español**

Garmin no deja instalar apps propias directo desde la computadora en la mayoría de relojes nuevos, pero sí permite subirlas a su tienda como **beta privada**: solo tú la ves y la instalas, sin revisión pública.

## 1. Cuenta de desarrollador
Entra a [developer.garmin.com/connect-iq](https://developer.garmin.com/connect-iq/) e inicia sesión con tu cuenta normal de Garmin. Acepta los términos de desarrollador.

## 2. SDK Manager
1. Descarga el **Connect IQ SDK Manager** para tu sistema desde la misma página.
2. Ábrelo e inicia sesión.
3. Pestaña **SDK**: descarga la versión más reciente y márcala como actual (*Use as current SDK*).
4. Pestaña **Devices**: descarga tu reloj (por ejemplo *Forerunner 170*).

En Linux el SDK Manager es un binario: descomprime el zip y corre `bin/sdkmanager`. El SDK necesita Java 17+.

## 3. Compilar

Si ya corriste `scripts/setup.sh`, tienes el ID de la app y la clave. Entonces:

```bash
./watch/build.sh              # versión para el simulador
./watch/build.sh package      # paquete .iq para subir
```

Para verla en el simulador:
```bash
SDK="$(cat ~/.Garmin/ConnectIQ/current-sdk.cfg)"
"$SDK/bin/connectiq" &                 # abre el simulador
"$SDK/bin/monkeydo" watch/bin/VidaFit.prg fr170
```

### Otros relojes
El paquete se compila para los modelos de `PRODUCTS` (por defecto `fr170 fr170m`). Para el tuyo, busca su ID en `~/.Garmin/ConnectIQ/Devices/` (es el nombre de la carpeta) y:

```bash
DEVICE=fr965 ./watch/build.sh
PRODUCTS="fr965 fenix8" ./watch/build.sh package
```

El diseño usa tamaños relativos a la pantalla, así que debería verse bien en relojes redondos. En relojes cuadrados (Venu Sq, Forerunner 70) puede que necesites ajustar posiciones en [`MainView.mc`](../../watch/source/MainView.mc).

## 4. Subir como beta
1. Entra a [apps.garmin.com/developer/upload](https://apps.garmin.com/developer/upload).
2. Sube `watch/bin/VidaFit.iq` y marca **Beta app**.
3. Llena lo mínimo (nombre, descripción, categoría) y un ícono cuadrado de 500×500 px. Las capturas son opcionales.
4. Espera a que el estado deje de decir **Pending Scan** (Garmin revisa el archivo; tarda de minutos a horas).

## 5. Instalar
- En el celular: app **Connect IQ** → tu perfil → *Mis aplicaciones* → Vida Fit → **Instalar**, o desde la página de la app en apps.garmin.com.
- Sincroniza el reloj con Garmin Connect.
- En el reloj: desde la esfera, baja a los glances → **Editar** → agrega **Vida Fit**.

## Actualizar
Cada vez que cambies algo: `./watch/build.sh package`, y en tu panel de desarrollador abre la app → **Upload a new version** con un número de versión **mayor** que el anterior. Espera el escaneo y pulsa *Actualizar* en Connect IQ.

## Cómo se usa
- **Glance**: lo que te queda del día y tus macros.
- **Abrir (START)**: pantalla de macros con anillo de calorías.
- **START otra vez o bajar**: **Entrenos**. "Descargar todos" baja la semana; tocar uno lo descarga; tocar uno que dice *Listo* lo empieza como entreno nativo.
- Ajustes (en Garmin Connect → tu reloj → Apps Connect IQ → Vida Fit → Ajustes): URL del puente y token del reloj, por si cambias de puente.
