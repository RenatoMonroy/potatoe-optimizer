# PotatoeOptimizer

PotatoeOptimizer es un addon para World of Warcraft que aplica de forma dinamica ajustes graficos y de interfaz segun el tipo de contenido, incluyendo arenas, campos de batalla, expediciones, mazmorras, bandas, ciudades y mundo abierto.

## Funciones

- Ajustes predefinidos para rendimiento, equilibrio visual, ciudades y configuraciones personalizadas
- Deteccion automatica del contenido y cambio de variables de consola
- Ajustes adaptativos de rendimiento en la version retail
- Optimizaciones automaticas de cola de hechizos, escala de renderizado, distancia de vision y pantallas de carga
- Copia de seguridad de ajustes y restauracion al desinstalar
- Escritura segura de variables durante combate y gestion de cambios externos
- Panel de ajustes, tutorial inicial, herramientas de diagnostico e informacion de ajustes
- Perfiles de optimizacion y controles mediante comandos

## Comandos

- `/popt` — abre el menu de ajustes
- `/poptimizer` — comando alternativo para abrir el menu
- `/popt help` — muestra los comandos disponibles
- `/popt <preset>` — aplica temporalmente un ajuste como `low`, `high`, `uber`, `city quality` o `custom 1`
- `/popt defrag` — ejecuta la desfragmentacion de memoria de GPU
- `/popt debug` — activa o desactiva el chat de diagnostico
- `/popt defaults` — restaura los ajustes predeterminados del addon

## Desarrollo

Este addon utiliza `InterfacePanelLib` para integrarse con el panel de ajustes de Blizzard. La biblioteca esta incluida en `src/Libs/InterfacePanelLib-1.0.lua` y se declara como dependencia opcional en `src/PotatoeOptimizer.toc`.

El codigo fuente esta organizado de la siguiente manera:

- `src/Core/` — espacio de nombres, constantes, utilidades y comandos
- `src/Data/` — ajustes predefinidos, variables, tipos de contenido y perfiles
- `src/Logic/` — aplicacion de variables, copias de seguridad, eventos, rendimiento adaptativo y deteccion de contenido
- `src/UI/` — panel de ajustes, componentes, tutorial, ventanas y modificaciones de la interfaz de Blizzard
- `src/Libs/` — bibliotecas incluidas

Para ejecutarlo localmente, copia el contenido de `src/` dentro de una carpeta llamada `PotatoeOptimizer` en `_retail_/Interface/AddOns` de World of Warcraft, o en el directorio correspondiente a la version Classic. Mantener el archivo `.toc` y la estructura de carpetas en la raiz de la carpeta del addon.

El flujo de publicaciones genera `PotatoeOptimizer.zip` con el contenido de `src/` al subir una etiqueta `v*`.

PotatoeOptimizer se distribuye bajo la licencia MIT y es un fork del addon Hyperframe
