# CopyPath para Finder

Extensión nativa de macOS (*Finder Sync Extension*) escrita en Swift que añade al menú de clic derecho de Finder opciones para copiar rutas completas al portapapeles y abrir [Warp](https://www.warp.dev) en el directorio actual.

## Funciones

- **1 archivo o carpeta seleccionado** → **Copiar ruta**: copia su ruta POSIX completa.
- **Varios elementos seleccionados** → **Copiar rutas (N)**: copia todas las rutas separadas por salto de línea (`\n`).
- **Espacio vacío dentro de un directorio (o carpeta en la barra lateral)** → **Copiar ruta de la carpeta**: copia la ruta completa del directorio actual.
- **Abrir en Warp** (en cualquiera de los menús anteriores): abre una pestaña nueva de Warp en la carpeta seleccionada, en la carpeta que contiene el archivo seleccionado o, sin selección, en la carpeta actual. Requiere tener Warp instalado.
- Icono adaptado automáticamente al modo claro y modo oscuro de macOS.

## Requisitos

- macOS 13.0 o superior
- Xcode Command Line Tools (`swiftc`, `codesign`)

## Compilar e instalar

```zsh
./build.sh
./install.sh
```

Si la opción no aparece de inmediato en el menú contextual, reinicia Finder:

```zsh
killall Finder
```

También puedes abrir `/Applications/CopyPath.app` para verificar el estado de la extensión o abrir directamente los ajustes de extensiones de macOS.

## Desinstalar

```zsh
./uninstall.sh
killall Finder
```

## Estructura del proyecto

- `Sources/FinderSync/FinderSync.swift`: extensión `FIFinderSync` que agrega las opciones al menú contextual y copia las rutas.
- `Sources/HostApp/AppDelegate.swift`: aplicación anfitriona mínima (`CopyPath.app`) requerida por macOS para alojar la extensión.
- `Resources/`: archivos `Info.plist` y entitlements de App Sandbox.
- `docs/backlog/`: ideas anotadas para más adelante.
- `build.sh`, `install.sh`, `uninstall.sh`: scripts de compilación, firma, instalación y desinstalación.
