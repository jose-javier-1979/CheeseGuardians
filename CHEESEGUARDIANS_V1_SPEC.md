# CheeseGuardians — especificación de construcción V1

**Revisión:** 1.0-M0 · 28/12/2026  
**Estado:** especificación aprobada por el titular. Autorizado únicamente M0; M1–M6 requieren sus propias validaciones.  
**Repositorio:** `jose-javier-1979/CheeseGuardians` · base `main` / `ff624d9783bdfce87ff4fe1eb88a7ac5b6601d15`.  
**Motor de ejecución y validación:** Xcode Cloud de Apple. Sin agentes Codex, sin llamadas a modelos de IA externos, sin API de pago y sin dependencias de generación de pago. No iniciar builds automáticos; cada ejecución de Apple consume sus propios minutos de cómputo, aunque estén incluidos en el plan del titular. Esta revisión documental no ejecuta builds ni modifica ajustes de App Store Connect.

## 1. Mandato y alcance

Construir un juego propio nativo de Apple que combine habilidad táctil, colección de animales, incubación de huevos, progreso persistente y defensa táctica en escenas 3D. El usuario controla cómo amasa y estira el queso, mejora su refugio y construye su equipo; cada ejemplar conserva su identidad al incorporarse a una batalla. El combate no debe ser un simulador pasivo de estadísticas: hay que elegir posiciones, priorizar blancos, gastar energía, evolucionar y rescatar huevos.

**La V1 tiene dos criterios diferentes:**

- **V1 Foundation / corte jugable (M0–M4):** ciudad/refugio básico, taller táctil, incubación, colección, campaña Reef completa de 15 oleadas, los seis guardianes marinos existentes y las cuatro formas de cada uno. Interfaz original y jugable con guardado, tutorial, derrota y victoria. Sin código de ejemplo incorporado como funcionalidad final.
- **V1 candidata a distribución (M5–M6):** ampliar el catálogo funcional a 30 guardianes y sus formas, con todos sus comportamientos, modelos, pruebas, rendimiento, localización y navegación aprobados. Los 306 registros de colección y 120 fichas se importan como contenido catalogado desde M1; no se confunde su presencia en datos con que todos sean visualmente jugables. Los elementos sin assets o comportamientos aprobados permanecerán bloqueados de manera explícita. No publicar como V1 completa hasta cerrar el alcance acordado.

Los seis marinos iniciales y la separación en hitos son una propuesta de desarrollo, no un recorte de la visión completa. La tabla de datos existente se usa como referencia para pruebas y contenido original del usuario, no como código ejecutable ni como aprobación automática de su equilibrio. No leer ni importar `F00_6.5_Foundation.md`, ni la antigua evaluación Markdown, ni scripts de juego de Roblox. No copiar personajes, mapas, interfaces, música o activos de juegos comerciales. Reutilizar únicamente recursos aportados/propios cuya procedencia y derechos se hayan verificado.

### 1.1 Plataformas

| Plataforma | Objetivo | Criterio |
|---|---|---|
| iPhone e iPad | Prioridad V1 | landscape para combate y taller; adaptar safe areas, pantallas y orientación; conservar orientación actual hasta aprobación del cambio |
| macOS | Versión nativa posterior al corte iOS | ratón/teclado, ventana redimensionable y menú contextual |
| visionOS | Mantener destino existente, sin prometer soporte V1 | validar aparte una experiencia de ventana y controles; no declarar experiencia inmersiva hasta ensayar en dispositivo |
| watchOS/tvOS | Fuera de V1 | no instalar runtimes ni añadir targets |

Mantener provisionalmente el objetivo mínimo 27.2 ya configurado. No bajar versión, cambiar firma, identificador de bundle, equipo de desarrollo ni capacidades sin aprobación y compilación por destino. Cloud verificado con Xcode 27.3; Mac del usuario con 27.2. Confirmar compatibilidad de las APIs del código y del formato de proyecto en ambos entornos antes de subir mínimos. Trabajar desde el proyecto existente; no crear un workspace paralelo innecesario.

## 2. Inventario REAL de partida (no confundir con implementación)

### 2.1 En GitHub, rama `main`

| Archivo/carpeta | Estado comprobado y acción |
|---|---|
| `CheeseGuardians.xcodeproj/project.xcproj` | Proyecto JSON de Xcode existente; un target de aplicación, destinos iOS/macOS/visionOS. Conservar su formato; validar cualquier modificación con Xcode. |
| `CheeseGuardians.xcodeproj/project.xcworkspace/contents.xcworkspacedata` | Workspace interno existente. No hace falta «Save as Workspace» para colaborar por GitHub. |
| `CheeseGuardians/MyApp.swift` | Punto de entrada mínimo `@main`, conservar y conectar al contenedor de servicios. |
| `CheeseGuardians/ContentView.swift` | Pantalla Hello World con import Playgrounds y macro de demostración. Sustituir solo en rama de desarrollo por navegación real y eliminar import/macro que no necesite el juego. |
| `CheeseGuardians/Assets.xcassets` | Catálogo de color base, sin arte final ni icono comprobados. |
| `CheeseGuardians.xcodeproj/xcuserdata/` | Preferencias personales rastreadas; excluir nuevas modificaciones, proponer limpieza en commit separado, sin borrar archivos del Mac. |

No hay pruebas compartidas, motor, recursos de juego, schemes compartidos ni scripts CI en `main`. Las ramas `experiment/xcode-cloud-codegen` y `experiment/xcode-cloud-codegen-output` contienen la prueba técnica de generación y XCTest; **no fusionar el contador sintético como código del juego**. Reutilizar el patrón demostrado, el esquema válido adaptado a los nuevos targets y los aprendizajes, no la lógica de prueba. Build 3: dos tests aprobados en iPhone 17 Pro / iOS 27.3. [Resultado de Apple](https://appstoreconnect.apple.com/teams/155a5285-a1b1-4d4d-81fa-8c96d0512d19/xcode-cloud/products/9af38fba-9122-4f0b-b196-c759a29d2490/builds/4172df17-4907-4e48-b8a9-ab69cd23edf5/summary).

### 2.2 Recursos ya disponibles, fuera del repositorio

Se inspeccionaron los archivos extraídos de recursos iOS (`work/Data`, `work/Models`, `work/QA`, `work/portraits`). No se importaron al repositorio en esta revisión; Xcode Cloud no puede acceder a esa carpeta local hasta que exista una importación autorizada y verificable. Los recuentos se corroboraron leyendo los JSON y listando los archivos, sin ejecutar el verificador antiguo. Los resultados de terceros/anexos y validez visual en Apple requieren pruebas nuevas.

| Archivo | Inventario verificado | Destino de uso |
|---|---|---|
| `Data/City.json` | 306 animales, 6 rarezas, 5 mutaciones, 8 quesos, 8 estaciones, 6 granjas, 7 rituales, 5.000 niveles declarados | Colección, economía, taller, incubación. Niveles altos son objetivo de progresión, no 5.000 pantallas. |
| `Data/Arena.json` | 120 registros en 6 categorías (`G` 30, `S` 24, `P` 24, `T` 18, `R` 12, `H` 12); 30 guardianes con I, II, III-A, III-B | Catálogo táctico; 24 especies tienen `model` nulo. |
| `Data/Upgrades.json` | 1.320 transiciones | Árbol táctico; coste, precondiciones, exclusiones, estadísticas desde la forma activa. |
| `Data/CoralRefuge.json` | 2 caminos, 12 anclajes clásicos, 7 enemigos, 3 poderes, 15 oleadas y 351 eventos de aparición | Primera campaña Reef original. |
| `Data/Guardians.xcstrings` | 240 claves (nombres y efectos, ES/EN) | Catálogo de traducciones; comprobar nombres de los elementos, pluralización y desbordamientos. |
| `Data/Topics.json` | 100 etiquetas temáticas; no hay preguntas completas | Backlog educativo; no declarar 100 lecciones implementadas. |
| `Models/*.usdz` | 31 archivos, 124.356.975 bytes: 24 formas marinas, 7 enemigos | Validar primero un ejemplar de cada especie. Carga diferida y liberación al salir de escena. |
| `portraits/*.png` | 31 retratos de referencia | Catálogo visual; comprobar coherencia de las formas del modelo con el retrato. |
| `QA/HistoricalRuns.json` | 3 partidas de referencia (victoria de daño, victoria de control, derrota); no son resultados nativos iOS | Replays de regresión solo si se reproducen entradas y reglas; conservar el dato histórico diferenciado. |
| `QA/USDChecks.json`, `SHA256SUMS`, `QA/Sources.json` | Evidencias y 31 registros de conversión; no equivalen a carga visual en RealityKit | Auditoría; comparar huellas de importación y volver a probar en Apple. |
| `art/Guardians.blend` y texturas originales | Fuente de producción artística; no empaquetarla en app | Mantener fuente fuera del target, con versión y procedencia. |

Huellas SHA-256 de los seis recursos tabulares extraídos (exactas en la inspección actual, antes de migrar sus esquemas):

| Archivo | SHA-256 |
|---|---|
| Arena.json | `1c7934e30cbd0895172265692147e4216e51abc3960fd68279f37383fb11e714` |
| City.json | `c27d9794862018bc35d672950f0e68d749546b92588bb6b7f1195b3fa8349c7a` |
| CoralRefuge.json | `9562d9bcc401aa9d1883bd926566a5628e6f600c4ca1f23a6af9209cdd4dd162` |
| Guardians.xcstrings | `ca9b053890628889d6297bf8b1714b846e8ffa0c35ee788379fe54868e8678be` |
| Topics.json | `fc006fd72f3269e397053d56b673af33fb6fd932af697826a486ec0b51ecb30a` |
| Upgrades.json | `86176f9b9916310513d955e8c22e6d42943b31d2dc770238ea53dcb9f33967a0` |

## 3. Tecnología, kits y licencias

| Kit/herramienta | Decisión | Razón y etapa |
|---|---|---|
| Swift / Foundation / SIMD / Observation | Base, incluidos en Xcode | Modelos puros, reloj, matemáticas, tipos seguros, estado observable; no tocar reglas desde la UI. |
| SwiftUI | Base | Menús, HUD, colección, taller, ajustes, accesibilidad e interfaz adaptativa. |
| RealityKit / RealityView | Base para escenas 3D | Volumen, mallas USDZ, cámara, transformaciones, animación y materiales. La lógica determinista no depende de colisiones del renderizador. |
| Reality Composer Pro | Herramienta de autoría a comprobar en Mac | Inspeccionar USDZ/escenas, ajustes de luz y materiales; no instalar por defecto en CI. |
| Core Haptics | M2; opcional por hardware | Respuesta al amasado, estiramiento, eclosión e impactos; fallback visual/sonoro y opción de desactivar. |
| AVFoundation + audio de RealityKit | M2–M3 | Efectos originales y controles independientes de volumen; nada de música extraída de otros juegos. |
| Game Controller, teclado y ratón | M5 | Adaptadores de entradas, función opcional; capacidad solo cuando se apruebe y se pruebe. |
| Metal / MetalKit | Solo después de perfilado | Optimización de deformación o render especial si hace falta; empezar por malla controlada con RealityKit. No incorporar un segundo motor gráfico sin evidencia. |
| Swift Package Manager | Base | Un paquete local `CheeseCore`, cero dependencias remotas inicialmente. Generador Swift CLI local sin librerías externas. |
| XCTest + XCUIAutomation | Base | Continuar con el entorno ya verificado: unit, UI y rendimiento. Suite de lógica en paquete, suites de integración/UI en proyecto. |
| Instruments / Xcode Organizer / OSLog | Base | Trazas, profiling real de CPU/GPU, memoria, energética, animación y frame pacing; sin enviar telemetría personal. |
| GameKit / CloudKit / StoreKit | Pendiente de diseño | Clasificación, sincronía y compras no forman parte del corte offline; no activar entitlements, pagos ni servicios de red todavía. |
| FileManager + Codable | Base | Guardado local versionado con escritura atómica, respaldo y restauración. Evita dependencia tácita de un servidor. |
| SwiftData | Opcional posterior | Evaluar si el catálogo consultable/guardado lo requiere; no usar dos mecanismos de persistencia sin motivo. |
| GameplayKit / SpriteKit / SceneKit | No necesarios inicialmente | La lógica por ticks y la escena 3D ya tienen una ruta clara. No añadir frameworks redundantes. |
| GitHub / Git / Xcode Cloud | Base, ya conectados | Fuente de verdad, ramas, commits, compilación y tests Apple. |
| Blender / OpenUSD | Autoría fuera de CI | Ya hay fuente y USDZ; validar modelos, materiales y permisos. No instalar Blender pesado en cada build. |

Apple SDK no requiere descargar un paquete por cada `import` ni agregar manualmente todos los frameworks en General; empezar con los imports necesarios y verificar el enlace de Xcode. Metal Toolchain existente no implica que debamos desarrollar shaders desde el principio. No descargar más simuladores, herramientas de modelos predictivos o versiones beta para ampliar alcance sin justificarlo. No instalar plugins de IA ajenos. El MCP bridge local se puede comprobar después como otra interfaz de herramientas, pero no es requisito para Xcode Cloud/GitHub y no proporciona por sí mismo generación autónoma en CI.

## 4. Arquitectura y archivos concretos a incorporar

Criterio: un único target app multi-plataforma, un paquete local de lógica y targets de tests compartidos. Cada archivo se incorpora cuando su funcionalidad pasa una prueba; no crear docenas de clases vacías ni `TODO` que aparenten implementación. Nombres propuestos, no archivos ya creados. La estructura se registra en GitHub en M0/M1 y se verifica la pertenencia al target; los scripts y el arte bruto no pertenecen a la app.

| Ruta desde raíz | Responsabilidad | Hito |
|---|---|---|
| `.gitignore` | excluir DerivedData/build, xcuserdata futuros, secretos, logs, resultados locales; no ignorar schemes ni contenido necesario | M0 |
| `CheeseGuardians.xcodeproj/project.xcproj` | actualizar framework/package/targets de prueba, no recrear proyecto | M0 |
| `CheeseGuardians.xcodeproj/xcshareddata/xcschemes/CheeseGuardians.xcscheme` | scheme compartido, app + tests, Debug para XCTest | M0 |
| `TestPlans/CGSmoke.xctestplan`, `TestPlans/CGRegression.xctestplan` | planes rápido e integral; crear con Xcode o estructura validada | M0/M4 |
| `Packages/CheeseCore/Package.swift` | paquete local de lógica pure Swift, targets y test target | M0 |
| `Packages/CheeseCore/Sources/CheeseCore/Domain/Identifiers.swift` | `SpeciesID`, `GuardianID`, `AnimalInstanceID`, `EggID`, `BattleID`; IDs estables y diferenciados | M1 |
| `…/Domain/Catalog.swift`, `CatalogLoader.swift`, `CatalogValidator.swift` | modelos tipados de tablas, carga y validación de referencias, disponibilidad | M1 |
| `…/Domain/Wallet.swift`, `TransactionLedger.swift` | monedas/perlas/energía separadas, operaciones atómicas, rechazos sin débito y claves idempotentes | M1 |
| `…/Domain/SeededRandom.swift`, `SimulationClock.swift` | algoritmo PRNG versionado, ticks enteros, semillas reproducibles, conversión de unidades | M1 |
| `…/Progression/PlayerProfile.swift`, `ProgressionRules.swift` | XP, desbloqueos, inventario, niveles y mutaciones | M1 |
| `…/Progression/EggIncubator.swift`, `AnimalInstance.swift`, `CollectionStore.swift` | creación de huevo, incubación, ritual, eclosión, identidad persistente | M2 |
| `…/Kneading/KneadingSession.swift`, `GestureSample.swift`, `KneadingScoring.swift` | sesión, muestras normalizadas, puntuación determinista; independiente del render | M2 |
| `…/Battle/BattleState.swift`, `BattleCommand.swift`, `BattleEvent.swift` | estado serializable, acciones e historial ordenado | M3 |
| `…/Battle/PathGraph.swift`, `PlacementRules.swift` | rutas A/B, progreso, distancias, colocación libre válida y anclajes clásicos | M3 |
| `…/Battle/WaveScheduler.swift`, `EnemyState.swift`, `GuardianState.swift` | apariciones por tick, vida, estado y objetivos | M3 |
| `…/Battle/CombatEngine.swift`, `Targeting.swift`, `EffectResolver.swift` | daño, armadura, ralentización, área, piercing, cooldowns y orden determinista | M3 |
| `…/Battle/UpgradeTree.swift`, `GuardianEvolution.swift`, `GuardianBehaviorRegistry.swift` | rangos, formas y efectos por ID; sin interpretar texto humano como reglas | M3 |
| `…/Battle/EggCustody.swift`, `PowerSystem.swift`, `BattleRewards.swift` | custodia, rescate, tres poderes, victoria/derrota y recompensa única | M3 |
| `…/Battle/BattleReplay.swift`, `BattleResult.swift` | semilla + comandos + huella de resultados, replay sin escena | M4 |
| `…/Persistence/SaveEnvelope.swift`, `SaveMigrator.swift`, `SaveRepository.swift` | schema versionado, migraciones; backup, recuperación y almacenamiento local | M1/M2 |
| `Packages/CheeseCore/Tests/CheeseCoreTests/*Tests.swift` | suites por módulo, datos puros, casos válidos/invalidos y regresiones | desde M0 |
| `CheeseGuardians/MyApp.swift`, `ContentView.swift` | composición inicial y router de pantallas | M1 |
| `CheeseGuardians/App/AppState.swift`, `AppRouter.swift`, `GameServices.swift` | coordinación de sesiones; servicios inyectables en tests | M1 |
| `CheeseGuardians/Features/Refuge/RefugeView.swift`, `WorkshopView.swift`, `IncubatorView.swift` | refugio navegable, queso manipulable, ritual y eclosión | M2 |
| `CheeseGuardians/Features/Collection/CollectionView.swift`, `GuardianDetailView.swift`, `LoadoutView.swift` | filtros, detalles, formas, catálogo y equipo | M2/M3 |
| `CheeseGuardians/Features/Battle/BattleView.swift`, `BattleHUD.swift`, `BattleResultView.swift` | partida, compra/colocación/pausa, HUD, resultados verificables | M3/M4 |
| `CheeseGuardians/Features/Tutorial/TutorialFlow.swift`, `TutorialOverlay.swift` | pasos contextuales, repetibles, no bloquear permanentemente | M2/M4 |
| `CheeseGuardians/Features/Settings/SettingsView.swift`, `AccessibilitySettings.swift` | sonido, hápticos, movimiento reducido, idioma, recuperación | M2 |
| `CheeseGuardians/Rendering/WorkshopScene.swift`, `CheeseDeformer.swift` | geometría localizada, elasticidad, retorno, materiales propios | M2 |
| `CheeseGuardians/Rendering/ReefScene.swift`, `RealityAssetLoader.swift`, `EntityPool.swift`, `SceneSynchronizer.swift` | escena, carga diferida USDZ, pool, sincronía con snapshots del motor | M3 |
| `CheeseGuardians/Rendering/CameraRig.swift`, `VFXController.swift` | cámara elevada, lectura de carriles, efectos coherentes y reducidos | M3/M4 |
| `CheeseGuardians/Input/GestureRouter.swift`, `PlacementInput.swift`, `ControllerAdapter.swift` | un gesto no duplica compras, coordenadas 3D, entradas adaptadas | M2/M5 |
| `CheeseGuardians/Audio/GameAudio.swift`, `Haptics.swift` | retroalimentación, opciones, soportes de hardware | M2 |
| `CheeseGuardians/Resources/Data/{City,Arena,Upgrades,CoralRefuge}.json` | datos versionados aprobados; importar sin reescribir en silencio | M1 |
| `CheeseGuardians/Resources/Models/` | USDZ originales elegibles; inventario y licencia, sin modelos faltantes falsos | M2–M5 |
| `CheeseGuardians/Resources/Portraits/` | retratos aprobados, asociar por ID/forma | M2 |
| `CheeseGuardians/Resources/Audio/` | efectos originales/licenciados y manifiesto | M2–M5 |
| `CheeseGuardians/Resources/Guardians.xcstrings`, `Localizable.xcstrings` | importación 240 claves y textos propios ES/EN | M1–M5 |
| `CheeseGuardians/Resources/AssetManifest.json` | IDs, rutas, hash, versión, autoría, derechos, estado de validación/modelo | M1 |
| `CheeseGuardians/Assets.xcassets/AppIcon.appiconset/`, `AccentColor.colorset` | icono original, identidad visual y estilos | M4/M5 |
| `CheeseGuardians/Generated/GeneratedCatalog.swift`, `GeneratedContentManifest.swift` | índices/metadata generados por esquema; no reglas mágicas ni contenido escrito a mano en esta carpeta | M1 |
| `CheeseGuardiansTests/CatalogIntegrationTests.swift`, `SaveIntegrationTests.swift`, `AssetLoadingTests.swift` | verificar recursos reales en bundle y correspondencia con core | M1–M3 |
| `CheeseGuardiansUITests/WorkshopUITests.swift`, `CollectionUITests.swift`, `BattleUITests.swift`, `AccessibilityUITests.swift` | interacciones y captura; filas de aceptación en §7 | M2–M4 |
| `CheeseGuardiansUITests/LaunchMetricsTests.swift`, `PerformanceTests` o suite equivalente | mediciones repetibles; rendimiento definitivo en dispositivos físicos | M4 |
| `Tests/Fixtures/` y `Tests/Reference/` | datos pequeños de aceptación, replays y registros históricos separados de resultados nativos | M1–M4 |
| `Tools/CGGenerator/Package.swift`, `Sources/CGGenerator/main.swift`, `Spec.swift`, `ContentGenerator.swift`, `Validator.swift`, `Tests/CGGeneratorTests/` | CLI nativa Swift sin APIs externas; valida Markdown, entrada JSON, output y esquema; determinista | M0/M1 |
| `ci_scripts/ci_post_clone.sh` | ejecutar CLI antes de compilar, localizar raíz y comprobar salida en la misma fase | M0 |
| `ci_scripts/ci_post_xcodebuild.sh` (opcional) | informar acción/resultados/exit code sin exigir fuentes efímeras del worker anterior | M0 |
| `Evidence/` | hashes, commit, links de build, casos verificados; resultados de release archivados | M0–M6 |
| `CHEESEGUARDIANS_V1_SPEC.md` | este contrato humano + bloque de configuración legible por el futuro generador | M0 |

`…/` en la tabla significa `Packages/CheeseCore/Sources/CheeseCore/`. Para mantener un único lugar de reglas, `CheeseCore` no importa SwiftUI, RealityKit, UIKit, AppKit, AVFoundation ni GameKit. La UI envía comandos tipados y presenta snapshots. La simulación y el guardado deben ser comprobables sin un GPU ni un dispositivo físico; render y haptics deben probarse aparte. No incluir `Tools`, `Tests/Reference`, fuente Blender, logs CI, ni el documento en el bundle de juego. Validar gestión de recursos SPM vs bundle de app, sin copias duplicadas.

## 5. Contrato de juego

### 5.1 Bucle de juego y reglas de progreso

1. Refugio: ver colección, dinero, huevos y producción. No mostrar botones inactivos engañosos.
2. Taller: seleccionar queso desbloqueado, manipularlo durante la sesión de referencia de 35 s. Estado elástico localizado bajo dedo; presión inferida de duración/recorrido, no depender de fuerza medida. Estirar hasta objetivos claros, plegar al centro y finalizar con retroalimentación de calidad. La puntuación depende de gesto real y tiempo simulado, no de clicks repetidos o framerate. Los cuatro umbrales de etapa existentes (0,22 / 0,44 / 0,67 / 0,87) se usan únicamente en el perfil de estiramiento de referencia; calibrar y probar el nuevo taller por separado. Sin pérdida de progreso por rotar/pausar involuntariamente.
3. Incubación: generar un huevo persistente, aplicar tiempos del queso de datos, completar ritual y eclosionar. Rareza y mutación tienen pesos enteros acumulados sobre 10.000. Selección mediante semilla inyectable y registro; cambios de tablas versionados, no alterar probabilidades escondidas. Cada ejemplar obtiene UUID propio diferente del ID de especie. Incubación persiste entre sesiones con reloj inyectable; no explotar fecha del dispositivo para reclamar dos veces.
4. Colección: mostrar estado, nivel, rasgos, hábitat, rareza, mutación, forma y próxima mejora. No todas las especies de ciudad tienen ficha táctica, crear tabla de mapeo explícita y revisada. Ejemplo de aceptación provisional: especie City 271 (tortuga carey) ↔ G09; conservar UUID al regresar del combate.
5. Equipo: seleccionar fichas elegibles sin gastar perlas; elegir después posición y evolución. Mostrar coste, rango, rol y estados bloqueados. Separar economía persistente de la economía de partida: ciudad inicia con 300 monedas; perfil arena 1.000 perlas, 100 energía, 3 huevos; perfil Reef 290 perlas, 35 energía, 3 huevos. No mezclar monedas de modos ni multiplicar recompensas por reintentos.
6. Batalla: defender nido de tres huevos, patrullar, priorizar portadores, decidir sobre oleadas, gastar energía, comprar/evolucionar o vender con confirmación de coste/reembolso. Recompensa tras resultado único, dar opción de revancha y regreso al refugio. No convertir ancho de pantalla o física visual en ventaja.

### 5.2 Catálogo táctico: 30 especies, no tres

| Familia | Guardianes de datos | Formas y alcance |
|---|---|---|
| Tierra G01–G06 | León, tigre, gorila, rinoceronte, elefante, lobo | I/II/A/B: 24 modelos pendientes |
| Mar G07–G12 | Tiburón, pulpo, tortuga, pez globo, pez espada, caballito de mar | I/II/A/B: 24 modelos USDZ presentes, carga/animación aún sin verificar en dispositivo |
| Aire G13–G18 | Águila, halcón, búho, murciélago, cóndor, colibrí | 24 modelos pendientes |
| Mitología G19–G24 | Dragón, fénix, unicornio, grifo, hidra, kraken | 24 modelos pendientes |
| Prehistoria G25–G30 | Tiranosaurio, triceratops, velociraptor, pteranodón, anquilosaurio, mamut | 24 modelos pendientes |

Los 30 guardianes tienen 120 formas estadísticas; ello no equivale a las 120 fichas tácticas (que incluyen otras categorías). Solo 24 formas cuentan con USDZ en el inventario actual. Para las 96 restantes, evaluar geometría, silueta, equipamiento, materiales y animaciones modulares; no es obligatorio fabricar 96 esqueletos separados. Exigir que cada forma se distinga a tamaño real en móvil. Los rangos tácticos son una dimensión aparte de las cuatro formas; no prometer cinco evoluciones lineales diferentes si los datos contienen base, intermedia y dos ramas excluyentes.

| Primer equipo | G | Coste base | Rol de referencia |
|---|---|---:|---|
| Tiburón | G07 | 180 | Caza portadores; ramas perforación/rescate |
| Pulpo | G08 | 160 | Ataque a 3 blancos; detección/aturdimiento |
| Tortuga | G09 | 140 | Aura, ralentiza portador, defensa |
| Pez globo | G10 | 125 | Púas multiobjetivo, expansión/bloqueo |
| Pez espada | G11 | 150 | Ataque en línea, penetración/intercepción |
| Caballito de mar | G12 | 120 | Ralentización, apoyo/abanico |

El código implementa cada efecto mediante `GuardianBehaviorRegistry` y handlers con parámetros tipados. Validar discrepancias de estadísticas y unidades; convertir la antigua unidad descriptiva de mapa a unidad lógica abstracta con una transformación explícita a metros RealityKit. Nunca ejecutar `effectES`/`effectEN` ni texto libre como código. Las habilidades de 24 guardianes pendientes permanecen deshabilitadas hasta tener handler y tests; no sustituir por ataques idénticos.

### 5.3 Reef: campaña íntegra de 15 oleadas

| Oleada | Nombre | Apariciones de referencia |
|---:|---|---:|
| 1 | Primeras burbujas | 7 |
| 2 | Grieta del sur | 10 |
| 3 | Agujas en el agua | 13 |
| 4 | Banco invasor | 24 |
| 5 | Corazas | 13 |
| 6 | Marea de tinta | 20 |
| 7 | Cazador del norte | 19 |
| 8 | Corriente rebelde | 24 |
| 9 | Doble infiltración | 22 |
| 10 | Asedio de coral | 26 |
| 11 | Profundidades | 22 |
| 12 | Dos corrientes | 39 |
| 13 | Asalto del arrecife | 34 |
| 14 | Última patrulla | 39 |
| 15 | Leviatán | 39 |
| **Total** | | **351** |

Datos: `CoralRefuge.json`. Los enemigos A–G son cangrejo rastrero, anguila aguja, cangrejo coraza, sepia sigilosa, camarón de enjambre, cazador abisal y leviatán del arrecife. Los tres poderes son Calm, Echo y Surge; energías, cooldowns y efectos proceden de `powers`. La simulación avanza con tick fijo 50 ms, independientemente de frames visuales; no usar un timer de UI como fuente de verdad. Orden por tick: procesar comandos válidos con orden estable, spawns, movimiento y estados, selección/impactos, custodia, recompensas, fin de oleada; cualquier cambio exige versionar y volver a verificar replays. Invariantes: no monedas negativas, no doble recompensa o doble rescate, objetivo muerto no es atacable, cada aparición ocurre una vez, pausa congela reloj y cooldown, final impide acciones posteriores.

En modo clásico: anclajes 12 y rutas A/B, empezar perfil de Reef; aplicación gráfica puede interpolar el movimiento. En arena ampliada: colocación libre, validación de superficie navegable, no bloquear caminos o nido, previsualizar alcance y cancelar sin débito. Al neutralizar un portador, huevo recuperable durante 25 ticks (1,25 s), volver al nido y contabilizar un rescate único al ejemplar que lo consiguió. Documentar desempates y redondeos explícitos: saldo entero, precios incrementales, no acumular redondeo de daño de forma en forma. Recalcular desde estadísticas de forma activa + rangos.

### 5.4 Dirección artística e interacción

Identidad visual propia: refugio y taller cálidos, biomas tridimensionales de colores coherentes, Reef submarino con contraste nítido de rutas, siluetas y portadores; cámara estratégica elevada, sin saturación de efectos. Los modelos y retratos existentes sirven de primer material; comparar `Swordfish_A/B`, `Turtle_I` y `G_I` en Quick Look, RealityKit y dispositivo antes de declararlos definitivos. Crear un único sistema de componentes visuales. Objetivo de resolución y tamaño de botones: controles táctiles >=44 pt, safe areas, texto legible en iPhone compacto, sin solapes, Dynamic Type en menús y alternativa a gesto de precisión. Feedback háptico y sonoro opcional. Textos ES/EN mediante claves, con VoiceOver para navegaciones, saldo, seleccionar/colocar, evolución y resultado; no depender solo de color. En dispositivo sin hápticos o controlador, jugar sin bloqueo. No confundir screenshots de Blender con screenshots del juego nativo.

## 6. Cómo hará trabajo el servidor de Apple (sin agentes ni gasto de API)

Un `.md` aislado no es una orden ejecutable de Xcode Cloud. La configuración de fuentes/targets y los scripts son lo que hace que Apple ejecute un proceso; la especificación contiene instrucciones para la futura implementación y un bloque JSON consumible por un CLI. El generador se incorpora en M0 y es un programa Swift preescrito que transforma datos declarativos en código, índices, validadores y tests parametrizados. No crea autónomamente arte, diseño, algoritmos o implementaciones arbitrarias a partir de lenguaje natural. No usar `curl` a API de IA, claves de terceros, ni un servicio remoto de generación. No incluir claves/firma/config.toml/certificados de Apple en el repositorio.

1. **M0 bootstrap**: clonar rama dedicada del proyecto, crear `Tools/CGGenerator` y su suite, añadir scheme/targets de test validando el formato actual del proyecto, scripts. El parser exige un bloque `cg-spec` con JSON válido, schemaVersion conocido, todos los campos obligatorios y límites; rechaza duplicados, rutas fuera de raíz y schema desconocido. `--validate-spec` funciona sin assets; `--generate` requiere todos los inputs del hito habilitado. Prueba independiente `specValidate` y `deterministicGeneration` en tempdir.
2. **CI `ci_post_clone.sh`**: executable con shebang, `set -euo pipefail`, raíz estable repo, `xcrun swift run --package-path Tools/CGGenerator cg-generator --validate-spec ...` y después `--generate ...` cuando los datos estén aprobados. Generar en staging temporal, validar, mover atómicamente a carpeta autorizada `CheeseGuardians/Generated/`, registrar commit/versión/hash de inputs y salidas. No seleccionar flags de Tests que hagan pasar por omisión. En M0 solo validar spec y generar una prueba/manifest trivial de infraestructura; no declarar gameplay implementado.
3. **Determinismo**: dos ejecuciones con los mismos inputs/versiones producen exactamente los mismos bytes (orden estable, newline LF, sin fecha/UUID aleatorio en fuentes generadas). Metadatos de build fuera del contenido determinista. Comparar SHA-256 y número de registros. Inputs y resultados deben pertenecer al mismo commit.
4. **Build y test**: usar scheme compartido y acción Test - iOS que ya compila para testeo; no añadir Build redundante. No depender de fuente generada presente en el worker de `test-without-building`. El Build 2 falló por esa suposición; el Build 3 pasó tras retirar el pre-hook estricto. Scripts posteriores opcionales condicionados a `CI_XCODEBUILD_ACTION`, sin forzar comprobaciones de archivos efímeros. No ignorar exit code; una falla real debe abortar.
5. **Salida**: exportar solo texto generado sintético y hashes en logs con allowlist y tamaño limitado; no volcar secretos ni datos del jugador. Los archivos creados por scripts no son un artefacto durable automático de Apple. Guardar logs, lista de tests, XCResult y pruebas de artefactos desde la interfaz, antes de su expiración; conservar salidas aprobadas en rama de GitHub mediante revisión y commit autorizado. La primera prueba ya demostró recuperación manual exacta por base64+SHA-256. No introducir token de escritura dentro de Xcode Cloud ni publicar archivos por push automático sin autorización específica. Revisión humana/de código de output antes de integración.
6. **Economía del cómputo**: workflow nuevo manual `CG V1 Foundation`, únicamente rama de desarrollo V1 exacta, un destino iPhone representativo, Xcode versión verificada y acción Test obligatoria, sin archivado duplicado, sin distribución, sin programación, sin trigger por cada commit hasta aprobación. El flujo experimental y Default quedan intactos. Ejecutar por hito, no por archivo. En M4 crear opción de regresión completa manual para iPhone compacto/representativo e iPad; macOS/visionOS evaluar luego. Apple dispone de cómputo propio; esta estrategia evita créditos de API/modelos, no promete coste cero ni minutos cero. Ante error, diagnosticar primero; no generar bucles de reintentos ni comprar capacidad adicional.

### Bloque único de configuración para el futuro parser

Este bloque está deliberadamente limitado a valores comprobados y decisiones de planificación; autoriza M0, pero no habilita ejecuciones automáticas. Un generador inicial debe leerlo y rechazar un hito distinto al autorizado. El Estado `draft` obliga a no iniciar CI hasta aprobación de alcance/recursos; después cambiar mediante commit autorizado a `approved` para el hito concreto. Los recuentos son **expectativas de validación de datos**, no tests aprobados.

```cg-spec
{
  "schemaVersion": 1,
  "project": "CheeseGuardians",
  "state": "approved",
  "authorizedMilestone": "M0",
  "baseCommit": "ff624d9783bdfce87ff4fe1eb88a7ac5b6601d15",
  "platformPriority": ["iOS", "macOS", "visionOS"],
  "minimumIOS": "27.2",
  "externalAIAllowed": false,
  "automaticBuildsAllowed": false,
  "distributionAllowed": false,
  "catalog": {
    "cityAnimals": 306,
    "arenaItems": 120,
    "guardianSpecies": 30,
    "forms": ["I", "II", "A", "B"],
    "firstPlayableGuardianIDs": ["G07", "G08", "G09", "G10", "G11", "G12"],
    "upgradeTransitions": 1320,
    "localizedCatalogKeys": 240,
    "referenceModels": 31,
    "referencePortraits": 31,
    "enabledEducationalLessons": 0
  },
  "reef": {
    "waves": 15,
    "spawnEvents": 351,
    "eventsPerWave": [7, 10, 13, 24, 13, 20, 19, 24, 22, 26, 22, 39, 34, 39, 39],
    "enemyTypes": 7,
    "tickMilliseconds": 50,
    "initialPearls": 290,
    "initialEnergy": 35,
    "initialEggs": 3,
    "eggRecoveryTicks": 25,
    "maxUnits": 6,
    "bossWave": 15,
    "bossSpawnTick": 160
  },
  "workshop": {"referenceSessionSeconds": 35},
  "resources": {
    "sourceState": "notImported",
    "dataRoot": "CheeseGuardians/Resources/Data",
    "requiredTables": ["City.json", "Arena.json", "Upgrades.json", "CoralRefuge.json"],
    "expectedSha256": {
      "City.json": "c27d9794862018bc35d672950f0e68d749546b92588bb6b7f1195b3fa8349c7a",
      "Arena.json": "1c7934e30cbd0895172265692147e4216e51abc3960fd68279f37383fb11e714",
      "Upgrades.json": "86176f9b9916310513d955e8c22e6d42943b31d2dc770238ea53dcb9f33967a0",
      "CoralRefuge.json": "9562d9bcc401aa9d1883bd926566a5628e6f600c4ca1f23a6af9209cdd4dd162"
    },
    "generatedRoot": "CheeseGuardians/Generated"
  },
  "cloud": {"scheme": "CheeseGuardians", "requiredAction": "Test - iOS", "referenceSimulator": "iPhone 17 Pro", "referenceRuntime": "27.3", "maxInitialDestinations": 1, "manualOnly": true},
  "acceptanceGroups": ["SPEC", "DATA", "CORE", "WORKSHOP", "COLLECTION", "BATTLE", "UI", "SAVE", "PERF", "RELEASE"]
}
```

## 7. Matriz de aceptación (no marcar Passed sin un resultado real)

Cada requisito se registra con ID y ruta de test; unidades y UI separadas. A falta de datos, prueba bloqueada con motivo; nunca mantener verde por omitir suite, mocks del motor que sustituyan comportamiento, `sleep` arbitrario, tests que solo comprueban `true` o ramas especiales que ganen artificialmente. Tests injectan únicamente semilla/fixture/reloj/sandbox persistente; ejercen las mismas reglas que la app. UI usa identificadores estables y assertions de resultado, no solo existencia de pantallas. Agregar captura al XCResult en momentos concretos, leer artefacto, registrar dispositivo y commit.

| ID | Nivel | Criterio verificable |
|---|---|---|
| SPEC-01 | CLI | parseo de esta revisión; rechaza JSON corrupto, claves requeridas ausentes, ruta traversal y salida fuera de Generated |
| SPEC-02 | CLI/CI | generación repetida, hashes iguales y salida solo dentro de allowlist; sin IA ni red añadida |
| SPEC-03 | CI | scheme compartido visible, build-for-testing y test-without-building exitosos; ambas suites ejecutadas y no vacías |
| DATA-01 | Unit | City 306 IDs únicos; 6 rarezas y 5 mutaciones suman 10.000 por tabla; 8 quesos con pesos válidos |
| DATA-02 | Unit | Arena 120 fichas, 30 G y 4 formas por G; rechazar IDs faltantes, modelos inexistentes en ítems elegibles, costes negativos |
| DATA-03 | Unit | Upgrades 1.320 IDs únicos, objetivo válido, prerequisito existente, no ciclos; rangos/ramas respetan límites, modelo estadístico consistente |
| DATA-04 | Unit | Reef 15 oleadas y 351 eventos, vector exacto de §5, tick entero y enemigo/carril válido |
| DATA-05 | Unit/integration | huellas de importación, inventario USDZ/PNG y `Guardians.xcstrings` 240 claves ES/EN; modelos sin assets no elegibles, no afirmar 100 lecciones |
| DATA-06 | Integration/device | cargar cada forma marina y enemigo en RealityKit, animación y material de referencia; registrar fallos de carga y captura en hardware |
| CORE-01 | Unit | wallet nunca negativo, compra sin saldo no descuenta, repetición de ID transacción exacta no duplica ni crédito ni rescate |
| CORE-02 | Unit | ticks/PRNG deterministas con semilla conocida; igualdad de estado y ledger tras repetir lista de comandos; pausa congela reloj |
| CORE-03 | Unit | rareza/mutación límites acumulados y semilla repetible; no usar datos no válidos; probar exactos cortes en vez de expectativa probabilística inestable |
| WORKSHOP-01 | Unit | muestras de estiramiento válidas vs inválidas, puntuación acotada; cadencia distinta de frames no altera salida para secuencia equivalente |
| WORKSHOP-02 | UI/device | flujo refugio → taller, seleccionar queso, iniciar, arrastrar, progreso cambia, finalizar, crea exactamente un huevo; cancelar no regala huevo |
| WORKSHOP-03 | Device | deforma en posición tocada y retorna con elasticidad observable; hápticos off y modo movimiento reducido funcionan |
| COLLECTION-01 | Unit | incubación con reloj inyectado, un huevo solo puede eclosionar una vez, UUID persistente, interrupción no duplica producción |
| COLLECTION-02 | UI | abrir colección, filtrar, eclosionar, elegir ejemplar, equipar y verificar que mismo ID consta al regreso de partida |
| BATTLE-01 | Unit/UI | tutorial real: 290 − 150 (G11 I) − 125 (II) = 15; forma II D=24, R=38, T=0,95 s. No usar cifra 26 para G11 (26 pertenece a G09 II). |
| BATTLE-02 | Unit | G11 II → A cuesta 235, D=39, T=0,90, cap=4; alternativa B cuesta 235, D=25, T=0,75, R=46, slow=20% 2 s al portador; brazos A/B excluyentes |
| BATTLE-03 | Unit/UI | perfil ampliado, selección de equipo no cobra; colocar equipo recomendado validado (la composición de 1.055 perlas descrita en nota de referencia debe cotejarse con datos antes del test); rechazar colocación sin saldo ni cambio de posición |
| BATTLE-04 | Unit | oleada 4 A: 12 E; B: 6 A + 6 E, separación de carril 40 ticks; comprobar orden real y 7 ticks de intervalo de camarones consecutivos donde corresponda a la tabla |
| BATTLE-05 | Unit | oleada 15 G aparece en A tick 160 (8 s), 351 apariciones acumuladas sin duplicación |
| BATTLE-06 | Unit | daño, armadura, efectos y cooldowns con ejemplos por seis marinos y por cada forma; handler no implementado impide selección |
| BATTLE-07 | Unit/UI | custodia, portador neutralizado, recuperación 25 ticks, rescate único por AnimalInstanceID; huevo no se perdió si volvió al nido |
| BATTLE-08 | Integration | completar 15 oleadas con replay ganador real; victoria/derrota correcta, cancelar/pausar segura, recompensas una vez; reproducir históricos solo tras adaptación de comandos |
| BATTLE-09 | UI | abrir Reef, elegir equipo, desplegar guardianes, comenzar oleada, observar saldo y contador, evolucionar, pausar/reanudar, salir/repetir. No confundir UI con render validado |
| SAVE-01 | Unit/integration | guardado atómico, recarga con mismo ID, migración, corrupción recupera respaldo o error claro sin sobrescribir progreso |
| SAVE-02 | UI | terminar app y reabrir, colección/progreso y ajustes persisten; resultados UI del test no alteran partida real |
| UI-01 | UI/device | iPhone compacto/iPad, ES/EN, accesibilidad, sin botones tapados; orientación adecuada, layouts adaptados; capturas de taller, colección, arena y resultado |
| UI-02 | UI/device | `cg.workshop.start`, `cg.workshop.finish`, `cg.egg.hatch`, `cg.collection.filter`, `cg.guardian.select.<id>`, `cg.battle.start`, `cg.battle.balance`, `cg.battle.evolve`, `cg.battle.pause`, `cg.battle.result`, `cg.settings.open`; IDs ligados a elementos reales accesibles |
| PERF-01 | Device | objetivos propuestos para iPhone base de soporte: media >=55 fps en 60 Hz en Reef normal, sin bloqueos sostenidos, registrar p95 de frame time y extremo de oleada; probar 10 min tras calentamiento. Ajustar objetivo con medición real, no simulado |
| PERF-02 | Device | medir lanzamiento, memoria pico/crecimiento después de 3 partidas y energía; presupuesto inicial sugerido <=350 MiB de memoria residente pico (validar con Instruments y modelo físico; atender regresión si lo excede). No cargar 31 USDZ a la vez |
| RELEASE-01 | CI/real | tests requeridos todos aprobados, número de casos esperado y efectivamente ejecutado, 0 fallos, builds/link/XCResult y hashes trazables, catálogos accesibles coherentes y ausencia de placeholders en alcance de release |
| RELEASE-02 | Revisión | 30 especies con comportamiento, 120 formas verificadas, arte aprobado, maniobra de derrota/victoria, localización y políticas de privacidad; cualquier reducción requiere aprobación explícita. Publicación separada y autorizada |

El motor de las seis especies marinas se prueba sin renderer; QA visual verifica el mismo estado observado en la escena. Registrar los tests que solo se pueden hacer en hardware físico como pendientes hasta realmente realizarlos. Aprobación de experiencia lúdica y equilibrio tras partidas humanas, no por la mera ausencia de excepciones.

## 8. Plan de ejecución por hitos y artefactos

| Hito | Entrega concreta | Gate (sin pasar automáticamente al siguiente) |
|---|---|---|
| M0 — Contrato y bootstrap | aprobar este contrato, schema/CLI, scheme, tests básicos, script CI; cero gameplay de ejemplo en app final | SPEC-01 a 03 y build real futuro aprobado; presupuesto autorizado |
| M1 — Datos y núcleo | importar 6 tablas con hashes; manifiesto/IDs, wallet, clock, guardado; catálogo con disponibilidad | DATA-01 a 05, CORE y SAVE básicos; UI catálogo real |
| M2 — Taller y colección | manipulación elástica, puntuación, incubación/ritual/identidad, un modelo de cada especie cargado, guardado | WORKSHOP, COLLECTION, SAVE, DATA-06 inicial y capturas reales en hardware |
| M3 — Combate Reef | seis marinos en cuatro formas, mapa/ticks, siete enemigos, poderes, 15 waves, economía, rescates | BATTLE-01 a 07, BATTLE-09; art/animación verificadas |
| M4 — Corte jugable completo | integración taller→huevo→colección→equipo→partida→recompensa→guardar, replays, tutorial, UI y métricas | BATTLE-08, UI, SAVE, PERF; probar por humano, revisar equilibrio |
| M5 — Expansión y plataformas | 24 guardianes restantes, 96 formas pendientes, datos/arte/handlers adicionales, ampliar macOS y verificar iPad | cobertura de 30, 120 formas, assets y tests; equipo aprueba nuevos elementos |
| M6 — Candidato | icono, localización completa del alcance, rendimiento, beta interna solo con autorización, informe de calidad | RELEASE-01 y 02, revisión manual, no publicación automática |

No comenzar M1 si no existe el acceso de Xcode Cloud a datos requeridos. Antes de importar los USDZ (~124 MB, ninguno supera 100 MB), acordar estrategia Git directa/LFS o paquete versionado, confirmar capacidad y derechos, comprobar que Apple obtiene el contenido real (no punteros LFS), deduplicar atlas solo tras pruebas de materiales. No incluir información personal, certificados ni archivo de firma privado. Si los assets aún no están en GitHub, informar bloqueo; no fabricar geometrías placeholder o identidades visuales para ocultarlo. No dar por hecho que las notas históricas se reproducen en el motor nuevo.

## 9. Entrega y protección de recursos

- No tocar `main`, las ramas de experimento ni el workflow Default. La fase de implementación creará su propia rama y workflow manual, después de aprobación. Cambios por hito pequeño y commit descriptivo. No hacer merge, archive de distribución ni submission sin revisión.
- Para cada ejecución: informe `Evidence/<hito>-<build>-results.json` con fuente, commit, Xcode/OS, tiempo de cómputo, casos esperados/ejecutados/aprobados/fallidos/omitidos, referencias a logs/XCResult, limitaciones y hash de salidas. Evidencias históricas no son resultados de Apple. No inventar porcentajes. No considerar código compilado equivalente a juego probado.
- Si el titular desea estrictamente cero minutos Apple, detener antes de Start Build; offline solo se prepara el repositorio y en su Mac podrá validarlo con Xcode local. El pipeline propuesto no requiere OpenAI API ni ejecutar un agente Codex. Xcode Cloud contabiliza su cómputo conforme al plan contratado; revisar por separado otros posibles costes (almacenamiento, licencias y pertenencia al programa de Apple). No es posible garantizar cómo se contabiliza esta conversación en su plan ChatGPT.
- La primera decisión que requiere validación: aprobar M0 (solo infraestructura, no cambios de contenido definitivo), aceptar estrategia iPhone/iPad y seis guardianes marinos como corte jugable, importar tablas originales verificadas y revisar derechos/estrategia de assets. Antes de presentar V1 final acordar si 30 guardianes completos y expediciones/ciudad/enseñanza adicionales son alcance de lanzamiento o fase posterior. Conservar los datos disponibles para no perder la amplitud de la idea.

## 10. Referencias de ingeniería

- Apple: [Writing custom build scripts](https://developer.apple.com/documentation/xcode/writing-custom-build-scripts) — momentos disponibles, scripts ejecutables y límites de persistencia de salida.
- Apple: [Environment variable reference](https://developer.apple.com/documentation/xcode/environment-variable-reference) — `CI_XCODEBUILD_ACTION`, `CI_COMMIT`, metadatos de ejecución.
- Apple: [Configuring your Xcode Cloud workflow’s actions](https://developer.apple.com/documentation/xcode/configuring-your-xcode-cloud-workflow-s-actions) — acción Test incluye construcción de productos de prueba.
- Apple: [Configuring your first Xcode Cloud workflow](https://developer.apple.com/documentation/xcode/configuring-your-first-xcode-cloud-workflow) — schemes, repositorio y artefactos; descargar evidencia nativa antes de expirar.
- Apple: [RealityView](https://developer.apple.com/documentation/realitykit/realityview), [LowLevelMesh](https://developer.apple.com/documentation/realitykit/lowlevelmesh) — contenido 3D y opción de malla deformable.
- Apple: [Core Haptics](https://developer.apple.com/documentation/corehaptics/chhapticengine), [Game Controller](https://developer.apple.com/documentation/gamecontroller), [XCTest](https://developer.apple.com/documentation/xctest) — soporte de hardware y validación.

**Cierre de revisión:** Es un documento de especificación y plan operativo. La primera herramienta de generación se incorpora con M0; su compilación y ejecución en Apple deben validarse. No se ha compilado juego ni se ha consumido un build de Apple por redactarlo. El titular aprobó el documento y el inicio de generación M0 el 28/12/2026; los hitos posteriores mantienen sus gates.
