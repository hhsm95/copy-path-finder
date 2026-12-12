# CopyPath para Finder

Extensión nativa de macOS (*Finder Sync Extension*) escrita en Swift que añade al menú de clic derecho de Finder una opción para copiar rutas completas al portapapeles.

## Funciones

- **1 archivo o carpeta seleccionado** → **Copiar ruta**: copia su ruta POSIX completa.
- **Varios elementos seleccionados** → **Copiar rutas (N)**: copia todas las rutas separadas por salto de línea (`\n`).
- **Espacio vacío dentro de un directorio (o carpeta en la barra lateral)** → **Copiar ruta de la carpeta**: copia la ruta completa del directorio actual.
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
- `build.sh`, `install.sh`, `uninstall.sh`: scripts de compilación, firma, instalación y desinstalación.
