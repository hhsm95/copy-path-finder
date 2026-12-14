# Backlog: resumir documentos con un LLM desde el clic derecho de Finder

Estado: idea, sin empezar (anotada el 2026-12-14).

## Objetivo

Seleccionar en Finder un PDF, DOCX, XLSX, PNG o JPG, elegir una opción del clic derecho y ver,
en un pequeño modal nativo, el resumen del documento generado por un LLM.

## Restricciones conocidas

- **Claude Max no incluye acceso a la API de Anthropic.** La API se factura aparte, por tokens.
  Lo que sí consume la suscripción es Claude Code en modo headless (`claude -p "..."`), que se
  puede invocar desde un script.
- Claude Code lee PDF, PNG y JPG de forma nativa.
  - DOCX: convertir antes con `textutil -convert txt -stdout archivo.docx` (incluido en macOS).
  - XLSX: convertir antes a CSV o pedir a Claude que lo procese con un script.
- **Apple Intelligence** no expone una "API de Siri". Hay dos vías:
  - Atajos (Shortcuts), acción **Use Model**: en el dispositivo, en Private Cloud Compute o con
    ChatGPT.
  - **Foundation Models framework** (Swift): modelo local, con un contexto de unos 4K tokens,
    así que los documentos largos se resumirían por partes.
- La extensión Finder Sync corre en **App Sandbox**: no puede ejecutar el CLI `claude`.

## Opciones

| Ruta | Entrada en Finder | Motor | Esfuerzo |
|---|---|---|---|
| A. Atajo con "Use Model" | Clic derecho → Acciones rápidas | Apple Intelligence | Sin código |
| B. Atajo con "Run Shell Script" → `claude -p` | Clic derecho → Acciones rápidas | Claude (plan Max) | Bajo |
| C. Integrado en esta extensión | Menú propio junto a "Copiar ruta" | Claude o Foundation Models | Alto |

- **A y B:** la acción "Show Result" o "Show Alert" de Atajos da el modal nativo sin escribir UI.
- **B:** usar la ruta absoluta del binario `claude`, porque Atajos no carga el `PATH` del usuario.
  Llamada de ejemplo:
  `claude -p "Resume este documento en español: <ruta>" --allowedTools Read`.
- **C:** la extensión avisaría a la app anfitriona (`CopyPath.app`) por XPC o por un URL scheme
  propio. La app, sin sandbox o con un helper, ejecutaría `claude -p` y mostraría el resultado en
  un `NSPanel`.

## Recomendación

1. Validar el flujo con la ruta **B**.
2. Si se usa a diario, pasar a la ruta **C** para tener el menú propio y un panel con mejor
   formato (Markdown, copiar resultado, reintentar).
