# CheeseGuardians — M1: catálogo, refugio y núcleo

Continuación del contrato V1. El proyecto conserva M0 y usa las seis tablas originales autorizadas. M1 genera índices tipados, índices de evolución, probabilidad acumulada, horarios de Reef y configuración de navegación. La interfaz consume estos índices y lee los datos originales incluidos en el bundle. Los modelos y retratos **no se importan todavía**. No se declaran animales adquiridos, combate ni incubación implementados; esos bucles pertenecen a M2–M4. No se modifica la rama main ni se habilitan distribuciones/IA externa. Iniciar una ejecución de Apple solo con aprobación explícita para los minutos incluidos.

La interfaz inicial ofrece refugio con saldo real, catálogo de especies y guardianes, búsqueda, filtro de rareza, lista de seguimiento persistente, detalle de las cuatro formas y planificación de Reef con rutas/oleadas reales. No habrá controles de combate, crianza o compra que no tengan comportamiento implementado. El motor de saldo, PRNG, reloj, persistencia y recuperación se prueba en Swift independiente del renderizador.

El bloque `cg-m1` es un contrato de ejecución: hashes exactos de las seis tablas, generación determinista a partir de ellas, lista de módulos y rutas cerradas. Ningún texto libre se evalúa como Swift ni como comando. El generador produce un archivo nuevo en Generated; si cambia un dato sin revisar su hash, falla. Los valores de catálogo no se duplican manualmente en la interfaz.

```cg-m1
{
  "schemaVersion": 1,
  "milestone": "M1",
  "modules": ["catalog", "evolution", "economy", "levels", "navigation", "testContract"],
  "tables": {
    "City.json": "c27d9794862018bc35d672950f0e68d749546b92588bb6b7f1195b3fa8349c7a",
    "Arena.json": "1c7934e30cbd0895172265692147e4216e51abc3960fd68279f37383fb11e714",
    "Upgrades.json": "86176f9b9916310513d955e8c22e6d42943b31d2dc770238ea53dcb9f33967a0",
    "CoralRefuge.json": "9562d9bcc401aa9d1883bd926566a5628e6f600c4ca1f23a6af9209cdd4dd162",
    "Guardians.xcstrings": "ca9b053890628889d6297bf8b1714b846e8ffa0c35ee788379fe54868e8678be",
    "Topics.json": "fc006fd72f3269e397053d56b673af33fb6fd932af697826a486ec0b51ecb30a"
  },
  "tabIDs": ["home", "animals", "guardians", "reef"],
  "eligibleModelsImported": false,
  "externalAIAllowed": false,
  "manualBuildOnly": true
}
```
