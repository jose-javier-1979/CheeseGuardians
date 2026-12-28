# CheeseGuardians — desarrollo local mediante pesos abiertos

## Arranque directo (Mac)

Esta rama conserva M0/M1 y el Markdown completo, autorizado de partida. El lanzador se limita a orquestar un modelo local; **no contiene implementaciones preprogramadas del juego**. La única modificación Swift preprogramada es la integración del nuevo recorrido en el refugio, mediante dos puntos de conexión controlados. La IA escribe los demás archivos. No es una prueba de generación ni un agente remoto.

1. Instala Ollama en macOS desde <https://ollama.com/download/mac>, o `brew install ollama` si ya usas Homebrew. No hace falta cuenta ni clave API. El script inicia su propio servidor local en loopback y deshabilita las funciones de nube. No se ejecuta en Apple CI.
2. Clona esta rama en una carpeta nueva, sin sustituir el proyecto que tienes en Documents ni `CheeseGuardians-M1`:

```zsh
mkdir -p "$HOME/Developer"
cd "$HOME/Developer"
if [ ! -e CheeseGuardians-LocalAI ]; then
  git clone --single-branch --branch development/v1-local-ai https://github.com/jose-javier-1979/CheeseGuardians.git CheeseGuardians-LocalAI
fi
cd CheeseGuardians-LocalAI && /usr/bin/python3 Tools/LocalGameBuilder/build_game.py
```

La aplicación Ollama puede estar cerrada. El lanzador descarga los pesos públicos de Qwen2.5-Coder 7B (Q4_K_M, ~4,7 GB) si faltan, solicita cada archivo al modelo, valida la forma de la respuesta, escribe candidatos y registra su huella. Repetir el mismo comando reanuda los archivos acabados. No hace commit, push ni compilación por sí solo.

**Recursos:** por defecto se recomienda >=12 GiB RAM (16 GiB preferibles), >=9 GiB libres en el volumen de modelos antes de descargar y >=2 GiB en el proyecto. Son guardas conservadoras, no garantía de que un contexto largo quepa. En un Mac con 8 GiB, `--model qwen2.5-coder:7b-instruct-q2_K` usa una cuantización menor (~3 GB, menor precisión); no es la opción recomendada para código de producción. En >=24 GiB puedes optar por `--model qwen2.5-coder:14b-instruct-q4_K_M` (~9 GB), con más consumo local. No se mezclan modelos tras comenzar a escribir fuentes. Si el almacenamiento interno es escaso, `--model-dir "/Volumes/NOMBRE_SSD/CG-Modelos"` emplea otro volumen montado; sustituye NOMBRE_SSD por el propio. No se elimina nada. Apple Xcode Cloud no paga el cómputo de Ollama; simplemente no se usan créditos de Codex ni API de pago en el lanzador.

## Qué genera

- 24 archivos Swift candidatos (uno sustituye PlayerProfile.swift), para lógica táctil, colección, persistencia, motor Reef en 15 oleadas, seis guardianes, poderes, economía y replays; además de render/interfaz/taller/incubación/colección/combate, ajustes, cobertura y suites de pruebas.
- Conexión controlada en ContentView.swift que conserva las rutas M1 y añade `Jugar · Taller y defensa del arrecife`.
- Informe local ignorado por Git: `.cg-local/progress.json`, con digest de modelo, commit, Markdown/hash, huella de cada fuente, tokens, limitaciones, interfaces y requisitos reclamados por el modelo; **no resultados de pruebas**. Archivos parciales y log de Ollama también se quedan en `.cg-local/`.

Cada solicitud recibe la especificación completa del repositorio (48.138 bytes en la base verificada), no sólo el bloque JSON o las instrucciones de cada archivo. El texto de reglas es el mismo que el documento aportado; este mantiene el estado M0 aprobado, para no alterar la infraestructura CI. Se añaden fragmentos de fuentes reales y ejemplos de datos; las seis tablas son verificadas por SHA-256 antes de la ejecución y se usan íntegras en tiempo de juego. El plan de 24 archivos abarca hitos M2–M4 y un inventario explícito de M5–M6; no equivale automáticamente a que 30 guardianes y 120 formas estén terminados. El modelo puede producir código incorrecto, incoherente o incompleto aunque una respuesta sea JSON válido. El script detiene al fallar, permite reanudar, y no ejecuta las fuentes del modelo ni les concede acceso a Terminal/Git/red. La comprobación de patrones y las huellas no constituyen una auditoría de seguridad del Swift generado.

## Después de que concluya la generación

1. Revisa `.cg-local/progress.json`, `git status --short`, `git diff` y todos los nuevos Swift (los no rastreados no salen en git diff). Revisa especialmente APIs de red/procesos, bloqueos de arte, determinismo, enlace, datos, guardado y accesibilidad; no ejecutar código sin esa revisión. El modelo puede declarar limitaciones o requisitos no cubiertos. Si se detiene, conserva el informe y el archivo `.part` y no borres el checkpoint. La reanudación rehúsa cambios ajenos.
2. Una vez revisadas las fuentes, desde esa misma copia `open CheeseGuardians.xcodeproj`. El generador determinista existente sigue siendo responsable de `GeneratedGameIndex.swift` en Apple; para una compilación local futura se ejecuta `xcrun swift run --package-path Tools/CGGenerator cg-generator --generate-m1 --root "$PWD"` si falta el índice. No se ha compilado ni probado todavía.
3. Antes de publicar nada en GitHub: el repositorio es público. Revisar la incorporación de fuentes creadas y los recursos. Los USDZ/retratos pendientes de autorización no se incluyen ni se suben. No usar `git add .`; añadir únicamente rutas Swift nuevas o modificadas, revisadas y autorizadas. **No enviar `.cg-local`, pesos de IA, datos de jugador, credenciales u otros archivos.** Con el commit revisado y empujado a `development/v1-local-ai`, configurar un workflow manual de Xcode Cloud para esa rama, o integrar en la rama foundation tras revisión. No tocar el workflow Default ni activar distribución. Apple usa sus horas de build/test; no descarga modelos locales ni ejecuta este script.
4. En Xcode Cloud, ejecutar el workflow Test - iOS manual, con un destino inicial y suite compartida. Analizar errores reales y después corregir código. No considerar el catálogo, las líneas generadas ni una compilación exitosa como la V1 completa. Quedan gates de activos autorizados, animaciones, hardware físico y equilibrio.

Documentación: <https://docs.ollama.com/faq> · <https://docs.ollama.com/capabilities/structured-outputs> · <https://ollama.com/library/qwen2.5-coder> · <https://developer.apple.com/xcode-cloud/>.
