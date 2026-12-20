# CLAUDE.md · Lista de compras (Flutter, Android)

Lee este archivo completo antes de hacer cualquier cosa. Contiene todo lo decidido hasta ahora; no hace falta preguntarle a Edwin lo que ya está aquí.

## 1. Quién y cómo trabajar

- El dueño es **Edwin Torres**. Responde **siempre en español**, con lenguaje sencillo y pasos concretos.
- Trabajamos **por etapas** (ver sección 7). Al terminar una etapa: muestra qué hiciste, cómo probarlo y **espera su visto bueno** antes de empezar la siguiente.
- **No publiques ni subas nada sin preguntar**: ni a GitHub (commit, push, PR), ni a Google Play Console, ni a GitHub Pages.
- Pide permiso antes de **descargar archivos** que no sean paquetes de `pub` (por ejemplo, fuentes o imágenes).
- Sé **objetivo**: si una regla, el diseño o un pedido se contradicen o tienen un problema, dilo claramente aunque no sea lo que Edwin quiere oír. Propón una solución.
- **Antes de cambiar un comportamiento**, la regla correspondiente debe estar en las reglas de negocio. Si no está o cambia, propón el texto de la regla y espera aprobación; luego actualiza `docs/reglas-de-negocio.md`.
- Cita los códigos **RN-xx** en el código (comentarios de doc) y en los nombres de las pruebas.

## 2. Objetivo del producto

App de **lista de compras para Android**, hecha en **Flutter**, pensada para **Honduras** (lempira por defecto).

- **Sin servidor y sin cuenta**: todos los datos viven en el teléfono (RN-01) y ninguna función requiere internet (RN-02). La única conexión es la verificación de la compra Pro con Google Play Billing (RN-74).
- Listas compartidas **por enlace comprimido** (zlib + base64url en el `#` de una URL de GitHub Pages), enviado por WhatsApp. Quien lo recibe obtiene una **copia**, no una lista sincronizada (RN-60 a RN-67).
- **Prioridad número uno: cumplir todos los requisitos y políticas de Google Play.** Antes de cada versión revisar: ficha de la tienda, política de privacidad, formulario de seguridad de los datos, targetSdk 36, App Bundle firmado y prueba cerrada (12 testers durante 14 días).

## 3. Datos fijos del proyecto

| Dato | Valor |
|---|---|
| Carpeta | `C:\Users\Edwin\source\repos\FlutterProjects\ListaDeCompras` |
| applicationId y namespace | `hn.quasar504.listadecompras` (**no se puede cambiar después de publicar**) |
| Paquete Dart | `listadecompras` |
| minSdk / compileSdk / targetSdk | 26 / 36 / 36 (en `android/app/build.gradle.kts`) |
| Versión | `version:` en `pubspec.yaml` (hoy 1.0.0+1) |
| Flutter / Dart | 3.47.4 / 3.13.3 (Windows) |
| Emulador | `Pixel_7` (en la última prueba no arrancó: se quedó "offline") |

## 4. Arquitectura (Clean Architecture)

```
lib/
  domain/          Reglas de negocio puras. Sin Flutter, sin Drift, sin Riverpod.
    constantes/    valores_configurables.dart: la tabla de RN-05, una constante por fila
    valores/       Objetos de valor: Dinero, Cantidad, Unidad, Categoria, Moneda, OrigenPrecio
    comun/         Resultado (Exito/Fallo), conversión texto <-> entero escalado y Fraccion (racional exacto con BigInt, RN-55)
    entidades/     Lista, ItemLista, Producto, PrecioCatalogo, UsoProducto
    reglas/        Funciones puras: CalculoPrecios (RN-14, 25, 34, 55), ResumenLista (RN-13, 14), OrdenLista (RN-26, 28), Sugerencias (RN-27)
    repositorios/  Interfaces abstractas (RepositorioListas, RepositorioAjustes)
    casos_de_uso/  CasosListas: crear, renombrar, terminar, borrar, agregar, editar, marcar, reordenar...
  data/            Implementaciones: base de datos Drift (SQLite) y repositorios concretos
    base_datos/    tablas.dart (esquema; las filas se llaman ...Fila), base_datos.dart (+ base_datos.g.dart generado)
    repositorios/  RepositorioListasDrift, RepositorioAjustesDrift
  presentation/    Pantallas y widgets. Solo muestran resultados del dominio.
    tema/          colores.dart (paleta), tema_app.dart (TemaApp.claro, TemaApp.splash y la extensión ColoresApp)
    comun/         FondoApp, Tarjeta, EstadoVacio
    splash/        Splash animado 3D
    inicio/        Contenedor con barra inferior: Listas, Catálogo, Ajustes
    listas/        Mis listas, lista abierta, agregar/editar producto
  app/             Raíz de composición: app.dart (MaterialApp) y dependencias.dart (providers)
test/              domain/, data/, presentation/ (misma estructura que lib/)
docs/              reglas-de-negocio.md y diseno/ (copias de los documentos publicados)
```

Reglas de dependencia: `presentation` → `domain` ← `data`. El dominio no importa a nadie. `app/` arma todo.

Convenciones:

- **La pantalla no decide nada** (RN-03, RN-70). Validaciones, cálculos, límites y lo que está bloqueado en la versión gratis viven en `domain`.
- **Dinero en centavos (`int`)** y **cantidades en milésimas (`int`)**. Nunca `double` para dinero ni cantidades. Para convertir texto usa `textoAEnteroEscalado` (no `double.parse`). Para los cálculos de RN-55 (precio × cantidad ÷ presentación, con factores kg/lb y galón/litro) usa aritmética exacta con `Fraccion` (`lib/domain/comun/fraccion.dart`, BigInt; no hace falta el paquete `decimal`) y redondea **una sola vez**, al final, al centavo, mitad hacia arriba.
- **Todo límite o umbral es una constante de `ValoresConfigurables`** con el mismo nombre que en la tabla de RN-05. No inventes constantes que no estén en la tabla.
- Un caso de uso que escribe varias cosas usa `_atomico`: si algo falla dentro, lanza `_Cancelar` y la transacción se deshace completa (nada queda a medias, ni siquiera un producto nuevo en el catálogo).
- Los errores esperados se devuelven como `Resultado` (`Exito` o `Fallo` con un mensaje en español listo para mostrar), no como excepciones.
- Nombres de clases, archivos y variables en **español** (como el código actual).
- Estado y dependencias con **Riverpod** (`flutter_riverpod` 3). Base de datos con **Drift** (`drift`, `drift_flutter`). Los enums del dominio se guardan con `textEnum`.
- Formato de montos siempre con `Dinero.formatear(moneda)` (RN-53): `L 1,250.00`. Un monto negativo se muestra sin signo, y el texto de la pantalla dice el sentido ("Te pasaste por L 150.00").
- Cada regla nueva lleva pruebas unitarias en `test/domain` con el código RN en el nombre del grupo o de la prueba.
- **Colores solo desde el tema** (decisión del 2026-12-19): los widgets toman los colores de `Theme.of(context).colorScheme` y de `context.coloresApp` (extensión `ColoresApp` en `tema_app.dart`: fondo, anillos, sombras, degradado del botón principal, progreso, barra inferior y estilo de las barras de Android). No escribas `Color(...)` ni uses `Colores.*` en un widget de la app; si falta un color, agrégalo a `Colores` y al tema. La única excepción es el splash, que pinta su propia ilustración con `Colores.*`.
- Accesibilidad: botones reales, etiquetas semánticas en íconos, contraste suficiente, respetar "reducir movimiento" (`MediaQuery.disableAnimationsOf`). Casillas de al menos 48 px en modo compra (RN-87).

## 5. Reglas de negocio

- Publicadas: https://claude.ai/artifact/T4pFykv2w8ca69ipSNxLTQ
- **Copia completa en `docs/reglas-de-negocio.md`** (revisión del 2026-12-19). Si no puedes abrir el enlace, usa la copia. Si Edwin cambia una regla, actualiza los dos (o pídele que actualice el publicado).

Resumen de lo clave:

- **RN-01 a RN-05**: datos locales, sin internet, reglas en el dominio, dinero en centavos, constantes con nombre.
- **RN-10 a RN-15 · Listas**: nombre de 1 a 40 caracteres; máximo 3 listas activas en la versión gratis; progreso = marcados ÷ total; total estimado con la nota "sin precio: N productos"; "Terminar compra" archiva (no borra) y ofrece pasar los pendientes a una lista nueva.
- **RN-20 a RN-28 · Productos en una lista**: el nombre se compara sin mayúsculas, tildes ni espacios extra (un producto por nombre normalizado en el catálogo); cantidad en milésimas, con decimales solo en lb, kg, litro y galón; unidades: unidad, lb, kg, litro, galón, paquete; 6 categorías en orden fijo (Frutas y verduras, Lácteos y huevos, Carnes, Granos y despensa, Limpieza, Otros); el mismo producto con la misma unidad suma cantidades; el precio estimado se toma del catálogo una sola vez (origen `catalogo`) o lo escribe el usuario (origen `manual`).
- **RN-30 a RN-37 · Catálogo, tiendas y precios**: un precio vigente por producto y tienda, y el anterior pasa al historial; cada precio guarda su presentación (cantidad y unidad); se compara por unidad base (libra, litro, unidad); un precio de más de 30 días es "viejo"; el "desde" es el precio por unidad base más bajo de la misma dimensión.
- **RN-40 a RN-47 · Comparador**: solo gana una tienda que tenga precio para todos los productos; repartir la compra entre hasta 3 tiendas se recomienda solo si ahorra más de L 40.00; el algoritmo de RN-44 es determinista, con reglas de desempate.
- **RN-50 a RN-55 · Moneda y cálculo**: **una sola moneda para toda la app, HNL por defecto (HNL, USD, GTQ, NIO, CRC). La moneda solo cambia el símbolo: no hay tasas de cambio ni conversiones.** Los cálculos usan aritmética decimal exacta y se redondean una sola vez.
- **RN-60 a RN-67 · Compartir por enlace**: JSON versionado, zlib + base64url tras el `#`; máximo 60 productos; partes de hasta 2000 caracteres (máximo 10); validar todo al recibir ("Este enlace está incompleto o dañado"); los precios recibidos en otra moneda no se importan.
- **RN-70 a RN-74 · Gratis y Pro**: gratis permite 3 listas, 2 tiendas y el comparador "en un solo lugar"; Pro desbloquea el reparto, el historial y quita los límites; al bajar de Pro no se borra nada.
- **RN-80 a RN-88 · Modo compra y presupuesto**: presupuesto opcional por lista; avisa antes de pasarse pero nunca bloquea; precio pagado aparte del estimado; deshacer durante 5 s; la pantalla no se apaga en modo compra.

## 6. Diseño

- Publicado: https://claude.ai/artifact/GLVDfgnq2nEwwpDTphUW8L
- **Copias en `docs/diseno/*.dc.html`** (HTML de cada pantalla; se pueden abrir y leer como texto). Pantallas: 0 Splash, 1 Mis listas (`Main`), 2 Lista abierta, 3 Agregar producto, 4 Catálogo, 5 Precios por tienda (`Producto`), 6 Dónde sale más barato (`Comparar`), 7 Moneda (`Monedas`), 8 Modo compra con presupuesto (`Compra`), 9 Acerca de y créditos, más el ícono adaptativo y el de Google Play (512 × 512).
- **Paleta (decisión de Edwin, 2026-12-19, con una imagen de referencia):**
  - **Splash 3D: se queda oscuro** como en el diseño publicado (`TemaApp.splash`, íconos claros en la barra de estado).
  - **Todas las pantallas después del splash usan una paleta clara** (`TemaApp.claro`): fondo menta casi blanco con anillos suaves; **tarjetas blancas con sombra suave** (`Tarjeta`, ya no cristal oscuro); texto principal verde muy oscuro (`#0F3B24`) y secundario gris verdoso (`#52705F`); **verde intenso** (`#1E8048`, `colorScheme.primary`) para el ícono y los botones principales (texto blanco); **verde lima** (`#A6E640`, `colorScheme.secondary` y `coloresApp.progreso`) para las etiquetas de precio y las barras de progreso. Íconos oscuros en la barra de estado.
  - El diseño publicado y las copias de `docs/diseno` son oscuros: **toma de ellos la distribución, los componentes y las animaciones, pero no los colores**.
  - Animaciones suaves de entrada, igual que en el diseño. Fuentes del diseño: **Space Grotesk** (títulos) e **Inter** (texto).
- Diferencia a tener en cuenta: el diseño de "Mis listas" dice "Compartida con 2 personas", pero según RN-60 compartir entrega una copia y no hay sincronización, así que la app no puede saber con cuántas personas está compartida. No copies ese texto; si hace falta, consúltalo con Edwin.

## 7. Plan por etapas

| # | Etapa | Reglas | Estado |
|---|---|---|---|
| 1 | Base: capas, base de datos local, tema, splash, ícono, targetSdk 36 | RN-01 a RN-05 | **Aprobada** (2026-12-19) |
| 2 | Listas y productos: crear, renombrar, archivar y borrar listas; agregar productos con cantidad, unidad, categoría y orden; total estimado | RN-10 a RN-28 | **Hecha**, falta que Edwin la apruebe y responda las decisiones de abajo |
| 3 | Catálogo, tiendas y precios: precio por tienda, presentación, precio viejo, "desde" | RN-30 a RN-37 | Pendiente |
| 4 | Comparador: dónde sale más barato, en un solo lugar o repartido | RN-40 a RN-47 | Pendiente |
| 5 | Modo compra y presupuesto | RN-80 a RN-88 | Pendiente |
| 6 | Moneda y ajustes | RN-50 a RN-55 | Pendiente |
| 7 | Compartir por enlace (WhatsApp + GitHub Pages) | RN-60 a RN-67 | Pendiente |
| 8 | Versión Pro con Google Play Billing | RN-70 a RN-74 | Pendiente |
| 9 | Publicación: App Bundle firmado, política de privacidad, seguridad de los datos, ficha de la tienda, prueba cerrada | Políticas de Google Play | Pendiente |

### Qué tiene la Etapa 1

- Proyecto creado con `flutter create --platforms android`.
- `domain`: `ValoresConfigurables` (toda la tabla de RN-05), `Dinero` (RN-04, RN-32, RN-53), `Cantidad` (RN-21), enums `Unidad` (con su dimensión), `Categoria` (en orden), `Moneda` (con su símbolo), `OrigenPrecio`, y `Resultado`.
- `data`: esquema Drift v1 con las tablas `Ajustes`, `Tiendas`, `Productos`, `Precios` (único por producto y tienda), `HistorialPrecios`, `Listas` (con presupuesto y campos ocultos de partes de enlace) e `ItemsLista` (con orden, marcado, precio estimado con origen y precio pagado). Las llaves foráneas están activadas y el borrado en cascada sigue RN-30 y RN-37. El esquema todavía no se ha publicado, así que se puede ajustar sin migración hasta la primera versión en Play.
- `presentation`: tema claro de la app y tema oscuro del splash (ver sección 6), `FondoApp` menta con anillos, `Tarjeta` blanca, splash animado (bolsa en 3D, chips, tarjeta de presupuesto; espera a que abra la base de datos; se salta tocando; respeta "reducir movimiento") y `PantallaInicio` con barra inferior y estados vacíos. El botón "Nueva lista" solo muestra un aviso por ahora.
- Android: ícono adaptativo vectorial con capa monocromática (`res/mipmap-anydpi/ic_launcher.xml`, `res/drawable/ic_launcher_*.xml`), arranque nativo **sin ícono** (pedido de Edwin: no debe verse otra pantalla antes del splash animado). Android 12+ obliga a mostrar su splash del sistema, así que en `values-v31/styles.xml` lleva un ícono transparente (`drawable/splash_vacio.xml`) y el verde `splash_medio`; en Android 8 a 11 `launch_background.xml` es solo el degradado del splash de Flutter. Nombre visible "Lista de compras". No se usan `flutter_launcher_icons` ni `flutter_native_splash` porque daban conflictos de versiones.
- **Fuentes** (2026-12-19): `assets/fuentes/Inter.ttf` y `SpaceGrotesk.ttf` (variables, del repositorio oficial google/fonts) con sus licencias `OFL-*.txt`. Un solo archivo por familia basta: se comprobó que Flutter aplica `FontWeight` al eje de grosor. Space Grotesk en títulos y números grandes (display, headline, titleLarge; constantes en `tema/fuentes.dart`), Inter en lo demás. **La pantalla "Acerca de y créditos" debe mencionar las dos fuentes y su licencia OFL.**
- La app se revisó en el emulador (Android 17). La versión debug tarda unos 3.5 s en arrancar y "se come" parte del splash: para revisar el splash usa la release.

### Pendientes de la Etapa 1

1. **Ícono de Google Play** de 512 × 512 PNG (diseño `IconoPlay`): se necesita para la Etapa 9.
2. **Firma de release**: `build.gradle.kts` firma el release con la llave de depuración; se cambia en la Etapa 9.

### Qué tiene la Etapa 2

- **Dominio**: `Nombre` (normalizar y validar, RN-10 y RN-20; la ñ se conserva), `Cantidad.avisoPara/sumar/paso/conUnidad` (RN-21, RN-24), `Unidad.plural`, `Fraccion`, las reglas de `reglas/` y `CasosListas`.
- **Datos**: `RepositorioListasDrift` (listas, productos de lista, catálogo mínimo, precios de tiendas activas, usos para sugerencias) y `RepositorioAjustesDrift` (solo lee la moneda; Ajustes llega en la Etapa 6). El esquema no cambió (solo los nombres `...Fila`).
- **Pantallas**: Mis listas (tarjetas con progreso y total, sección "Compras terminadas"), lista abierta (resumen, categorías, casillas de 48 px, arrastrar para ordenar, menú: cambiar nombre, actualizar precios desde el catálogo, terminar compra, eliminar), agregar/editar producto (compras frecuentes, cantidad con − y +, chips de unidad y categoría, precio opcional). Las listas archivadas se abren solo para leer.
- `esProProvider` devuelve siempre `false` hasta la Etapa 8.
- 98 pruebas que pasan.

### Decisiones de la Etapa 2 que Edwin debe aprobar

Las reglas no las cubren. Se implementaron así y hay que pasarlas a `docs/reglas-de-negocio.md` (y al documento publicado) cuando Edwin las apruebe:

1. **RN-15**: la lista nueva con los pendientes lleva **el mismo nombre** que la terminada, y cada producto conserva cantidad, unidad, categoría, precio estimado con su origen y orden.
2. **RN-12**: mensaje al crear una lista en el límite: "La versión gratis permite 3 listas activas. Termina o elimina una para crear otra" (la regla solo tenía el texto para importar).
3. **RN-24**: si al sumar se escribe un precio, ese precio reemplaza al de la fila (origen `manual`); si no se escribe, la fila conserva el suyo.
4. **Editar un producto**: el nombre no se cambia (sería otro producto); si la unidad nueva coincide con otra fila del mismo producto, las dos se juntan (RN-24); si el precio venía del catálogo y cambia la unidad, se recalcula (RN-25).
5. **RN-23**: la categoría elegida en la lista no cambia la del catálogo. Un producto nuevo entra al catálogo con la categoría y la unidad elegidas.
6. **RN-27**: "más agregados" cuenta filas de listas (sumar a una fila existente no cuenta otra vez). Empates: el más reciente y luego el nombre.
7. **Problema en RN-34/RN-36**: paquete y unidad son de la misma dimensión y se comparan 1 a 1 (un paquete de 10 tortillas "vale" lo mismo que 1 tortilla). Afecta RN-25 ahora y el comparador después. Propuesta: tratar paquete como dimensión propia (solo se compara con paquete).
8. **Diseño**: no se pusieron la etiqueta "En curso"/"Sábado" de las tarjetas ni el botón de buscar de "Mis listas" (no hay regla); "Comprar", "Compartir" y "Ver dónde sale más barato" llegan en sus etapas. Los chips elegidos y el "+" usan verde intenso (en el diseño eran lima), según la paleta clara.

### Mejoras anotadas por Edwin (para hacer más adelante)

Comentarios de uso que no son errores. No cambian reglas por sí solos; cuando se trabajen, proponer la solución (y la regla, si hace falta) y esperar su visto bueno.

1. **Cantidad con decimales poco intuitiva** (2026-12-20): en "Agregar producto" la unidad por defecto es "unidad", así que el teclado no deja escribir decimales hasta que el usuario elige lb, kg, litro o galón (RN-21, RN-22). Confunde. Buscar una forma más clara (por ejemplo, poner la unidad antes que la cantidad, una nota bajo el campo o sugerir la unidad según el producto).

## 8. Comandos útiles (PowerShell, en la carpeta del proyecto)

```powershell
flutter pub get                       # instalar dependencias
dart run build_runner build           # regenerar base_datos.g.dart después de cambiar tablas.dart
flutter analyze                       # debe decir "No issues found!"
dart format lib test                  # formatear el código
flutter test                          # todas las pruebas
flutter emulators --launch Pixel_7    # abrir el emulador
flutter run                           # correr en el teléfono o emulador conectado
flutter build apk --debug             # APK de prueba
flutter build apk --release           # APK release (para revisar animaciones y splash)
adb install -r build\app\outputs\flutter-apk\app-release.apk   # instala conservando los datos (flutter install los borra)
flutter build appbundle --release     # App Bundle para Play (Etapa 9, con firma propia)
```

Antes de dar una etapa por terminada: `flutter analyze` sin problemas, `flutter test` en verde y la app compilando.
