# AutoLoot

**Versión 1.7.1 | World of Warcraft 3.3.5a**

AutoLoot es un addon diseñado para agilizar la gestión de botín cuando el jugador es el **Maestro Despojador (Master Loot)**. Permite seleccionar objetos manualmente y configurar una lista personalizada de recogida automática.

## Características

- Selección individual o múltiple de objetos.
- Lista persistente de objetos autorizados para recogida automática.
- Filtros de calidad para la recogida automática.
- Validación del botín y recogida secuencial con confirmación mediante eventos del juego.
- Registro de actividad en el chat local.
- Interfaz compacta con iconos, colores de calidad y descripciones emergentes.
- Botón desplazable en el minimapa y configuración persistente.

**Nota:** La recogida automática está desactivada por defecto. El proceso se detiene ante cambios inesperados del botín, errores o ausencia de confirmación del juego.

## Desarrollo

Desarrollado en **Lua** mediante la API de World of Warcraft 3.3.5a. Utiliza eventos de botín, comprobación de permisos, componentes nativos de interfaz y almacenamiento mediante `SavedVariables`, sin dependencias externas.

## Instalación desde GitHub

1. Descarga el ZIP del repositorio y descomprímelo.
2. Elimina cualquier sufijo como `-main` o `-1.7.1` de la carpeta para que se llame **`AutoLoot`**.
3. Comprueba que `AutoLoot.toc`, `Core.lua`, `Options.lua` y `Minimap.lua` estén directamente dentro de esa carpeta.
4. Copia `AutoLoot` a `World of Warcraft/Interface/AddOns/`.
5. Activa el addon desde el menú **Complementos** del juego.

## Comandos

| **Comando** | **Acción** |
|---|---|
| `/cal` | Mostrar u ocultar la configuración. |
| `/cal on` | Activar el addon. |
| `/cal off` | Desactivar el addon y detener la recogida. |
| `/cal loot` | Mostrar la ventana de selección del botín disponible. |

---

*Proyecto independiente, no afiliado a Blizzard Entertainment. World of Warcraft es una marca de Blizzard Entertainment.*
