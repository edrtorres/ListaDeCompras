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
- Listas compartidas **como archivo JSON** (`<nombre de la lista>.json`), enviado por WhatsApp desde el menú Compartir de Android. Quien lo recibe lo abre tocándolo en WhatsApp o con "Importar lista" y obtiene una **copia**, no una lista sincronizada (RN-60 a RN-67). No hay enlaces ni GitHub Pages (decisión de Edwin, 2026-12-20).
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
| Repositorio | `https://github.com/edrtorres/ListaDeCompras` (rama `main`; público desde el 2026-12-20, decisión de Edwin) |
| Página web | `https://edrtorres.github.io/ListaDeCompras/` (carpeta `web/`, se publica sola con `.github/workflows/pagina.yml` al cambiar `web/`) |
| Google Search Console | Propiedad `https://edrtorres.github.io/ListaDeCompras/` verificada el 2026-12-20 con `web/google597bca52a811ba22.html`: **no borrar ese archivo**. Sitemap en `web/sitemap.xml` (actualiza `lastmod` si cambian las páginas) |
| Política de privacidad | `https://edrtorres.github.io/ListaDeCompras/politica-de-privacidad.html` (contacto: etorres504hn@gmail.com) |
| Emulador | `Pixel_7` (en la última prueba no arrancó: se quedó "offline") |

## 4. Arquitectura (Clean Architecture)

```
lib/
  domain/          Reglas de negocio puras. Sin Flutter, sin Drift, sin Riverpod.
    constantes/    valores_configurables.dart: la tabla de RN-05, una constante por fila
    valores/       Objetos de valor: Dinero, Cantidad, Unidad, Categoria, Moneda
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
    inicio/        Contenedor con barra inferior: Listas, Catálogo, Resumen, Ajustes
    panel/         Pestaña Resumen (RN-90 a RN-97): pantalla_panel.dart y graficos.dart (cifras y barras animadas)
    acerca/        Acerca de y créditos (RN-58), se abre desde Ajustes; enlaces con ServicioEnlaces (canal `hn.quasar504.listadecompras/enlaces` en MainActivity, solo https y mailto)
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
- Revisión de arquitectura (2026-12-21): el dominio no importa Flutter ni paquetes; las pantallas no importan `data`; los cálculos (por ejemplo, `CuentasCompraReglas.sobranSiCompraTodo` y `avanceGasto`, `Unidad.admiteDecimales`) viven en el dominio. Las pantallas grandes se reparten en archivos `part` por responsabilidad (`pantalla_lista_resumen.dart`, `pantalla_lista_terminar.dart`, `inicio/barra_inferior.dart`). Las licencias OFL de las fuentes van dentro de la app y se registran en `LicenseRegistry` (`main.dart`).
- Un caso de uso que escribe varias cosas usa `_atomico`: si algo falla dentro, lanza `_Cancelar` y la transacción se deshace completa (nada queda a medias, ni siquiera un producto nuevo en el catálogo).
- Los errores esperados se devuelven como `Resultado` (`Exito` o `Fallo` con un mensaje en español listo para mostrar), no como excepciones.
- Nombres de clases, archivos y variables en **español** (como el código actual).
- **Textos en dos idiomas (RN-56)**: ningún texto visible se escribe suelto en un widget ni en el dominio. Los de las pantallas van en `presentation/textos/textos_app.dart` (`context.t.nombre`, español e inglés juntos); los del dominio y de `data` (mensajes de error, unidades, categorías, guía, Pro) en `domain/textos/textos.dart` (`Textos.actual`, que `app.dart` fija con el idioma). Al agregar un texto, escribe las dos versiones. Las pruebas corren en español (`idiomaTelefonoProvider` y `_appEnEspanol` en `test/ayudas/app_prueba.dart`).
- Estado y dependencias con **Riverpod** (`flutter_riverpod` 3). Base de datos con **Drift** (`drift`, `drift_flutter`). Los enums del dominio se guardan con `textEnum`.
- Formato de montos siempre con `Dinero.formatear(moneda)` (RN-53): `L 1,250.00`. Un monto negativo se muestra sin signo, y el texto de la pantalla dice el sentido ("Te pasaste por L 150.00").
- Cada regla nueva lleva pruebas unitarias en `test/domain` con el código RN en el nombre del grupo o de la prueba.
- **Colores solo desde el tema** (decisión del 2026-12-19): los widgets toman los colores de `Theme.of(context).colorScheme` y de `context.coloresApp` (extensión `ColoresApp` en `tema_app.dart`: fondo, anillos, sombras, degradado del botón principal, progreso, barra inferior y estilo de las barras de Android). No escribas `Color(...)` ni uses `Colores.*` en un widget de la app; si falta un color, agrégalo a `Colores` y al tema. La única excepción es el splash, que pinta su propia ilustración con `Colores.*`.
- Accesibilidad: botones reales, etiquetas semánticas en íconos, contraste suficiente, respetar "reducir movimiento" (`MediaQuery.disableAnimationsOf`). Casillas de al menos 48 px en la lista (RN-87).

## 5. Reglas de negocio

- Publicadas: https://claude.ai/artifact/T4pFykv2w8ca69ipSNxLTQ
- **Copia completa en `docs/reglas-de-negocio.md`** (revisión del 2026-12-20). **El documento publicado todavía no tiene los cambios del 2026-12-20** (archivo, moneda escrita, aviso de unidad, productos solo desde el catálogo, compra en la lista, flujo de Listas simplificado, RN-16 Repetir, RN-17 guía, presentación en el producto, RN-56 idioma y RN-57 apariencia): Edwin debe actualizarlo. Si no puedes abrir el enlace, usa la copia. Si Edwin cambia una regla, actualiza los dos (o pídele que actualice el publicado).

Resumen de lo clave:

- **RN-01 a RN-05**: datos locales, sin internet, reglas en el dominio, dinero en centavos, constantes con nombre.
- **RN-10 a RN-15 · Listas**: nombre de 1 a 40 caracteres; máximo 3 listas activas en la versión gratis; progreso = marcados ÷ total; total estimado con la nota "sin precio: N productos"; "Terminar compra" archiva (no borra) y ofrece pasar los pendientes a una lista nueva.
- **RN-20 a RN-28 · Productos en una lista**: el nombre se compara sin mayúsculas, tildes ni espacios extra (un producto por nombre normalizado en el catálogo); cantidad en milésimas, con decimales solo en lb, kg, litro y galón; unidades: unidad, lb, kg, litro, galón, paquete; 6 categorías en orden fijo (Frutas y verduras, Lácteos y huevos, Carnes, Granos y despensa, Limpieza, Otros); el mismo producto con la misma unidad suma cantidades; el costo estimado se calcula dinámicamente con el menor precio vigente compatible entre tiendas activas. No se guarda ni se solicita precio manual por producto.
- **RN-30 a RN-37 · Catálogo, tiendas y precios**: un precio vigente por producto y tienda, y el anterior pasa al historial; cada precio guarda su presentación (cantidad y unidad); se compara por unidad base (libra, litro, unidad); un precio de más de 30 días es "viejo"; el "desde" es el precio por unidad base más bajo de la misma dimensión.
- **RN-40 a RN-47 · Comparador**: solo gana una tienda que tenga precio para todos los productos; repartir la compra entre hasta 3 tiendas se recomienda solo si ahorra más de L 40.00; el algoritmo de RN-44 es determinista, con reglas de desempate.
- **RN-50 a RN-55 · Moneda y cálculo**: **un solo símbolo de moneda para toda la app, que el usuario escribe en Ajustes (1 a 4 caracteres, sin espacios ni números; "L" por defecto). Solo cambia el símbolo: no hay tasas de cambio ni conversiones, y siempre 2 decimales.** Los cálculos usan aritmética decimal exacta y se redondean una sola vez.
- **RN-60 a RN-67 · Compartir por archivo**: JSON versionado sin comprimir, un solo archivo; máximo 150 productos y 100 KB; no lleva montos ni moneda; validar todo al recibir ("Este archivo no es una lista válida"); los precios de tienda no se comparten y la lista importada usa el catálogo local.
- **RN-22, RN-34 y RN-38 · Presentación en el producto** (Edwin, 2026-12-21): la presentación (cantidad + unidad, "Huevos · 30 unidad") se pone al crear o editar el producto en el catálogo; un precio de tienda es **solo el monto** por esa presentación (la hoja del precio pide tienda y precio). En la lista solo se ofrecen unidades de la misma dimensión (lb/kg, litro/galón, unidad, paquete; paquete es dimensión propia). Al cambiar la presentación, los precios de la misma dimensión se recalculan y los de otra pasan al historial, con confirmación. Ya no existe el aviso de unidad. La base de datos v6 migra los datos (`data/base_datos/presentacion.dart`).
- **RN-70 a RN-77 · Gratis y Pro** (Edwin, 2026-12-21): gratis permite 2 listas, 50 productos en el catálogo (subió de 20 a 50 el 2026-12-21), 2 tiendas y el comparador "en un solo lugar"; importar sí. Pro quita los límites y desbloquea repetir (RN-76), compartir (RN-77) y el reparto con sus ajustes (RN-73). Las opciones de Pro se ven con la etiqueta "PRO" (`EtiquetaPro`, `TextoConPro`) y al tocarlas o llegar a un límite se abre `mostrarHojaPro` (`comun/pro.dart`) con "Pasarme a Pro" y "Ahora no"; los títulos viven en `EstadoPro`. Al bajar de Pro no se borra nada. **El historial de precios se guarda pero no tiene pantalla**: no prometerlo en la app ni en la ficha hasta hacerla.
- **RN-56 · Idioma** (Edwin, 2026-12-21): español o inglés. Sin elección, el del teléfono: español si el teléfono está en español, inglés en cualquier otro idioma. En Ajustes, "Idioma" (Español / English) se guarda en la clave `idioma` y manda sobre el del teléfono. No se traducen los nombres que escribe el usuario ni cambia el formato del dinero. El nombre del ícono sale de `res/values/strings.xml` ("Shopping List") y `values-es` ("Lista de compras").
- **RN-57 · Apariencia** (Edwin, 2026-12-21): modo claro y oscuro. Por defecto sigue el modo del teléfono (`ThemeMode.system`, cambia en vivo); en Ajustes, "Apariencia" (Automático / Claro / Oscuro) se guarda en la clave `apariencia`. `TemaApp.oscuro` y `ColoresApp.oscuro` salen de la misma construcción que el claro (`_Paleta` en `tema_app.dart`): fondo verde bosque (`Colores.bosque*`), tarjetas de cristal verde oscuro, hojas `hojaOscura`, texto `textoClaro`/`textoGrisClaro`, verde `verdeClaro` (ícono oscuro encima) y la misma lima. **Todo color nuevo necesita su versión oscura** y pasar 4.5:1 (prueba en `tema_test.dart`). El splash es siempre oscuro.
- **RN-80 a RN-88 · Presupuesto y compra**: presupuesto opcional por lista, ingresado como el dinero que lleva el comprador e independiente de los precios; **la compra se hace tachando en la misma lista** (no hay pantalla de modo compra); avisa antes de pasarse pero nunca bloquea; **no hay precio pagado** (las cuentas usan el estimado de RN-25); deshacer durante 5 s; la pantalla no se apaga con una lista activa abierta.
- **Borrar deslizando** (Edwin, 2026-12-21; RN-15, RN-37): deslizar a la izquierda borra una lista (Activas o Compradas) o un producto del catálogo, con "Deshacer" durante `segundosDeshacer` (`comun/borrar_deslizando.dart`: `DeslizarParaBorrar`, `borradosPendientesProvider`, `mostrarDeshacer`). Borrar una lista **nunca** borra productos del catálogo; un producto solo se borra desde el Catálogo y RN-37 lo impide si está en una lista activa. Ojo: en Mis listas, deslizar sobre una tarjeta borra; las pestañas se cambian tocándolas o deslizando fuera de las tarjetas.
- **RN-90 a RN-97 · Resumen (panel)** (Edwin, 2026-12-21): cuarta pestaña con métricas calculadas en el dominio (`reglas/panel.dart`, `entidades/panel.dart`, `panelProvider`) a partir de las compras terminadas y los precios guardados: gasto del mes contra el anterior y gasto por mes (`mesesPanel`) gratis; gasto por categoría, precios que cambiaron (`maxCambiosPrecio`), tiendas que convienen y lo más comprado (`maxMasComprados`) con Pro (`EstadoPro.panelCompletoDisponible`). Todo es estimado con los precios (no hay precio pagado). Gráficos con un solo color del tema, descripción para TalkBack y sin animación con "reducir movimiento".

## 6. Diseño

- Publicado: https://claude.ai/artifact/GLVDfgnq2nEwwpDTphUW8L
- **Copias en `docs/diseno/*.dc.html`** (HTML de cada pantalla; se pueden abrir y leer como texto). Pantallas: 0 Splash, 1 Mis listas (`Main`), 2 Lista abierta, 3 Agregar producto, 4 Catálogo, 5 Precios por tienda (`Producto`), 6 Dónde sale más barato (`Comparar`), 7 Moneda (`Monedas`), 8 Modo compra con presupuesto (`Compra`), 9 Acerca de y créditos, más el ícono adaptativo y el de Google Play (512 × 512).
- **Paleta (decisión de Edwin, 2026-12-19, con una imagen de referencia):**
  - **Fondo verde salvia perla** (Edwin, 2026-12-21: probó el verde bosque oscuro y pidió volver a este): degradado `Colores.salviaArriba/Medio/Abajo`, anillos `Colores.anilloSalvia`. Lo que va directo sobre el fondo usa `coloresApp.textoSobreFondo` (verde muy oscuro) y `textoSuaveSobreFondo` (gris verdoso). Las acciones principales son **botones flotantes lima solo con "+"** (`BotonMas`), sin texto: Listas, Catálogo, Agregar producto y Agregar precio. Texto o íconos sueltos sobre el fondo nunca en lima (no se leen): verde intenso. Íconos oscuros en las barras de Android, sin la capa oscura detrás de los 3 botones (`systemNavigationBarContrastEnforced: false`). **La app cubre toda la pantalla** (Edwin, 2026-12-21): pantalla completa sin la barra de estado ni los botones de Android (`SystemUiMode.immersiveSticky` en `main.dart`; aparecen un momento al deslizar desde el borde) y también la zona de la cámara (`windowLayoutInDisplayCutoutMode` = `shortEdges` en `values-v28` y `values-v31/styles.xml`). **Probar siempre con navegación de 3 botones** (el teléfono de Edwin la usa): nada se ve detrás de los botones de Android (`FondoApp` tapa esa franja) y el final de cada lista usa `espacioFinal`.
  - **Menú inferior flotante** (`_BarraInferior`): cápsula de cristal blanco al 92 % (Edwin, 2026-12-21: volver al color de antes) separada del borde; la pestaña elegida lleva una píldora verde suave (primary al 12 %, sin lima; Edwin, 2026-12-21) que se desliza con efecto resorte, con ícono y texto en verde intenso; alto 58, justo encima de los botones de Android, el ícono se levanta, crece y se rellena, y vibra suave. Sin animaciones con "reducir movimiento".
  - **Formularios y confirmaciones en hojas inferiores verde menta, nunca diálogos ni blancos** (Edwin, 2026-12-21): `mostrarHoja` y `HojaFormulario` en `comun/dialogos.dart` (`confirmar`, `elegirOpcion`, `pedirTexto`, producto, precio, tiendas e importar los usan). El color sale del tema: `Colores.hoja` (hojas, diálogos y menús), `tarjetaArriba` (campos y chips) y `tarjetaAbajo` (cajas dentro de las hojas). Los botones de texto usan `Colores.verdeTexto` para pasar 4.5:1 sobre la menta.
  - **Ningún botón lleva texto** (Edwin, 2026-12-21: "estoy cansado de decirte que en los botones evites texto"): en hojas, formularios, confirmaciones, la guía, Pro y la lista se usa `BotonIcono` (`comun/boton_icono.dart`: ✕ cancelar, ✓ guardar, bote de basura para borrar, lima para "Dónde comprar") con el nombre en el tooltip; "Deshacer" es un ícono ↶. Excepción: el menú del "+" de Mis listas (Nueva lista / Importar lista) lleva etiqueta porque es un menú. En la burbuja de la guía los botones no tienen tooltip (está fuera del Navigator); en las pruebas se buscan con `botonGuia`.
- **Todos los botones flotantes solo con ícono** (`BotonMas` y `BotonFlotante`): Listo (✓ con insignia del número), Terminar compra (✓✓) y Repetir (↻ con insignia PRO). El nombre va en el tooltip para TalkBack; en las pruebas se buscan con `find.byTooltip`.
  - **Splash 3D: se queda oscuro** como en el diseño publicado (`TemaApp.splash`, íconos claros en la barra de estado).
  - **Todas las pantallas después del splash usan una paleta clara** (`TemaApp.claro`): fondo menta casi blanco con anillos suaves; **tarjetas de cristal verde menta con efecto 3D** (decisión del 2026-12-21; nunca blancas); texto principal verde muy oscuro (`#0F3B24`) y secundario gris verdoso (`#52705F`); **verde intenso** (`#1E8048`, `colorScheme.primary`) para el ícono y los botones principales (texto blanco); **verde lima** (`#A6E640`, `colorScheme.secondary` y `coloresApp.progreso`) para las etiquetas de precio y las barras de progreso. Íconos oscuros en la barra de estado.
  - El diseño publicado y las copias de `docs/diseno` son oscuros: **toma de ellos la distribución, los componentes y las animaciones, pero no los colores**.
  - Animaciones suaves de entrada, igual que en el diseño. Fuentes del diseño: **Space Grotesk** (títulos) e **Inter** (texto).
- **Principios de experiencia de uso (Edwin, 2026-12-20).** Toda pantalla o cambio se revisa contra estos cuatro:
  1. **No saturar de texto**: mostrar en lugar de explicar (íconos, colores, cifras, chips). Mensajes de una línea; las explicaciones largas solo si el usuario las pide (al tocar).
  2. **Cumplir el objetivo**: armar la lista, saber cuánto va a gastar y dónde sale más barato. Lo que no ayude a eso se esconde o se quita.
  3. **Intuitiva y fácil**: una acción principal clara por pantalla, valores por defecto correctos, prevenir el error en lugar de avisarlo después.
  4. **Aspecto moderno**: transiciones entre pantallas, respuesta visual y táctil en botones y controles, cifras y barras animadas, hojas inferiores en lugar de diálogos para formularios. Siempre respetando "reducir movimiento".
  5. **Estándares de UI y buenas prácticas**: Material Design 3 y las guías de calidad de apps Android de Google; accesibilidad WCAG 2.2 nivel AA (contraste 4.5:1 en texto, áreas táctiles de 48 dp, etiquetas para TalkBack, no depender solo del color); texto que crece hasta 200 % sin cortarse; borde a borde y gesto "atrás predictivo" de Android; las 10 heurísticas de usabilidad de Nielsen (estado visible, deshacer, prevenir errores, coherencia, reconocer en lugar de recordar).
- Diferencia a tener en cuenta: el diseño de "Mis listas" dice "Compartida con 2 personas", pero según RN-60 compartir entrega una copia y no hay sincronización, así que la app no puede saber con cuántas personas está compartida. No copies ese texto; si hace falta, consúltalo con Edwin.

## 7. Plan por etapas

| # | Etapa | Reglas | Estado |
|---|---|---|---|
| 1 | Base: capas, base de datos local, tema, splash, ícono, targetSdk 36 | RN-01 a RN-05 | **Aprobada** (2026-12-19) |
| 2 | Listas y productos: crear, renombrar, archivar y borrar listas; agregar productos con cantidad, unidad, categoría y orden; total estimado | RN-10 a RN-28 | **Hecha**, falta que Edwin la apruebe y responda las decisiones de abajo |
| 3 | Catálogo, tiendas y precios: precio por tienda, presentación, precio viejo, "desde" | RN-30 a RN-37 | **Hecha en el código**, falta que Edwin la revise y apruebe |
| 4 | Comparador: dónde sale más barato, en un solo lugar o repartido | RN-40 a RN-47 | **Hecha en el código**, falta que Edwin la revise y apruebe |
| 5 | Modo compra y presupuesto | RN-80 a RN-88 | **Hecha en el código**, falta que Edwin la revise y apruebe |
| 6 | Moneda y ajustes | RN-50 a RN-55 | **Hecha en el código**, falta que Edwin la revise y apruebe |
| 7 | Compartir por archivo JSON (WhatsApp) | RN-60 a RN-67 | **Hecha en el código**, falta que Edwin la revise y apruebe |
| 8 | Versión Pro con Google Play Billing | RN-70 a RN-74 | **Hecha en el código**, falta que Edwin la revise y apruebe |
| 8b | Resumen (panel) y borrar deslizando | RN-90 a RN-97, RN-15, RN-37 | **Hecha en el código** (2026-12-21), falta que Edwin la revise y apruebe |
| 9 | Publicación: App Bundle firmado, política de privacidad, seguridad de los datos, ficha de la tienda, prueba cerrada | Políticas de Google Play | Pendiente |

### Qué tiene la Etapa 1

- Proyecto creado con `flutter create --platforms android`.
- `domain`: `ValoresConfigurables` (toda la tabla de RN-05), `Dinero` (RN-04, RN-32, RN-53), `Cantidad` (RN-21), enums `Unidad` (con su dimensión) y `Categoria` (en orden), `Moneda` (símbolo escrito por el usuario), y `Resultado`.
- `data`: esquema Drift (hoy v7) con las tablas `Ajustes`, `Tiendas`, `Productos`, `Precios` (único por producto y tienda), `HistorialPrecios`, `Listas` (con presupuesto; la v4 quitó los campos de partes de enlace) e `ItemsLista` (con orden y marcado; el costo estimado se deriva de precios vigentes por tienda, y en una lista archivada es el costo guardado al terminar, RN-15). Las llaves foráneas están activadas y el borrado en cascada sigue RN-30 y RN-37.
- `presentation`: tema claro de la app y tema oscuro del splash (ver sección 6), `FondoApp` menta con anillos, `Tarjeta` blanca, splash animado (bolsa en 3D, chips, tarjeta de presupuesto; espera a que abra la base de datos; se salta tocando; respeta "reducir movimiento") y `PantallaInicio` con barra inferior y estados vacíos. El botón "Nueva lista" solo muestra un aviso por ahora.
- Android: ícono adaptativo vectorial con capa monocromática (`res/mipmap-anydpi/ic_launcher.xml`, `res/drawable/ic_launcher_*.xml`), arranque nativo **sin ícono** (pedido de Edwin: no debe verse otra pantalla antes del splash animado). Android 12+ obliga a mostrar su splash del sistema, así que en `values-v31/styles.xml` lleva un ícono transparente (`drawable/splash_vacio.xml`) y el verde `splash_medio`; en Android 8 a 11 `launch_background.xml` es solo el degradado del splash de Flutter. Nombre visible "Lista de compras". No se usan `flutter_launcher_icons` ni `flutter_native_splash` porque daban conflictos de versiones.
- **Fuentes** (2026-12-19): `assets/fuentes/Inter.ttf` y `SpaceGrotesk.ttf` (variables, del repositorio oficial google/fonts) con sus licencias `OFL-*.txt`. Un solo archivo por familia basta: se comprobó que Flutter aplica `FontWeight` al eje de grosor. Space Grotesk en títulos y números grandes (display, headline, titleLarge; constantes en `tema/fuentes.dart`), Inter en lo demás. La pantalla "Acerca de y créditos" (`presentation/acerca/`, RN-58) menciona las dos fuentes con su licencia OFL y Material Icons (Apache 2.0).
- La app se revisó en el emulador (Android 17). La versión debug tarda unos 3.5 s en arrancar y "se come" parte del splash: para revisar el splash usa la release.

### Pendientes de la Etapa 1

1. ~~Ícono de Google Play~~: hecho el 2026-12-21 en `docs/play/icono-512.png`. En `docs/play/` también están la imagen destacada, las capturas de la ficha (es y en, 1080 × 1920), los textos de la ficha (`ficha-de-la-tienda.md`) y las respuestas de seguridad de los datos (`seguridad-de-los-datos.md`). Si cambian permisos, SDK o lo que la app envía, actualiza ese formulario y la política.
2. **Firma de release**: `build.gradle.kts` ya lee la llave de subida de `android/key.properties` (no se sube a GitHub). Mientras ese archivo no exista, el release se firma con la llave de depuración, que Google Play rechaza. Falta que Edwin cree la llave (`keytool`) y la guarde en un lugar seguro.

### Qué tiene la Etapa 2

- **Dominio**: `Nombre` (normalizar y validar, RN-10 y RN-20; la ñ se conserva), `Cantidad.avisoPara/sumar/paso/conUnidad` (RN-21, RN-24), `Unidad.plural`, `Fraccion`, las reglas de `reglas/` y `CasosListas`.
- **Datos**: `RepositorioListasDrift` (listas, productos de lista, costos derivados de precios de tiendas activas y usos para sugerencias) y `RepositorioAjustesDrift` (solo lee la moneda; Ajustes llega en la Etapa 6).
- **Pantallas**: Mis listas (tarjetas con progreso y total, sección "Compras terminadas"), lista abierta (resumen, categorías, casillas de 48 px, arrastrar para ordenar, menú: cambiar nombre, compartir, terminar compra, eliminar), agregar/editar producto (compras frecuentes, cantidad con − y +, chips de unidad y categoría; sin campo de precio). Las listas archivadas se abren solo para leer.
- `esProProvider` devuelve siempre `false` hasta la Etapa 8.
- 98 pruebas que pasan (hoy 257).

### Decisiones de la Etapa 2 (resueltas por Edwin el 2026-12-21)

Ya están en `docs/reglas-de-negocio.md`:

1. **RN-15**: la lista nueva con los pendientes lleva el **nombre por defecto de hoy** (no el de la terminada) y los productos pendientes con su cantidad, unidad y orden; usa los precios de hoy y la app lo avisa: "Compra terminada. Lo que faltó está aquí, con los precios de hoy".
2. **RN-12**: mensaje al crear una lista en el límite: "La versión gratis permite 2 listas activas. Termina o elimina una para crear otra". Aprobada como está.
3. RN-23: ya no aplica (la categoría sale siempre del catálogo).
4. **RN-27**: "más agregados" cuenta filas de listas (sumar a una fila existente no cuenta otra vez). Empates: el más reciente y luego el nombre. Aprobada como está.
5. Paquete como dimensión propia: resuelta con la presentación en el producto.
6. **Diseño**: sin la etiqueta "En curso"/"Sábado" en las tarjetas ni el botón de buscar en "Mis listas"; chips elegidos y "+" en verde intenso/lima según la paleta clara. Aprobada como está.

### Revisión de lógica y reglas (2026-12-20)

Edwin pidió revisar todo el proyecto (etapas 1 a 8) y corregir lo que encontrara. Se corrigió, con pruebas (147 en total):

- **Compartir (RN-60 a RN-67)**: cada parte mide como máximo 2000 caracteres ya numerada; con más de 60 productos se ofrecen solo los pendientes (RN-63); al recibir se rechazan fragmentos demasiado largos, vacíos o con datos inválidos; las partes recibidas se guardan con su número de productos, se detectan partes repetidas o con total distinto, el nombre lleva "(n/t)" hasta que llegan todas, y el límite de RN-12 y de 60 productos se revisa por grupo; la pantalla de inicio ofrece agregar a la lista del grupo, combinar con otra o agregar como nueva.
- **Terminar compra (RN-15, RN-72)**: si pasar los pendientes rompería el límite de listas, se avisa antes de archivar.
- **Comparador (RN-40 a RN-47)**: solo cuentan tiendas activas, el ahorro mínimo usa el ajuste del usuario, se muestran "recomendado / no recomendado", los precios viejos usados y la fecha promedio real.
- **Catálogo (RN-34 a RN-37)**: un costo que redondea a 0 ya no se toma como "sin precio"; orden por precio por unidad base; "desde" en la unidad por defecto; borrar un producto revisa las listas antes de confirmar; el precio viejo usa el ajuste.
- **Modo compra (RN-80 a RN-88)**: "Cancelar" ya no termina la compra; el precio pagado no se rellena con el estimado; avisos RN-83/RN-85/RN-86 en el dominio; los precios pagados se guardan con la presentación del producto y solo en tiendas activas.
- **Pro (RN-72 a RN-74)**: al bajar de Pro quedan activas las 2 tiendas con más precios (el usuario puede cambiar cuáles) y al volver a Pro se reactivan; la facturación verifica las compras al abrir (un reembolso quita Pro) y se puede restaurar.
- Mensajes de error armados con las constantes de RN-05.

Quedó pendiente (necesita decisión o permiso de Edwin):

1. ~~Abrir enlaces directo en la app~~: ya no aplica, se comparte por archivo (2026-12-20).
2. ~~RN-84 desde la lista normal~~: ya no aplica; no hay modo compra ni precio pagado (2026-12-20).
3. ~~Pantalla "Acerca de y créditos"~~: hecha el 2026-12-21 (RN-58).
4. ~~Decisión 5 (paquete = unidad)~~: resuelta el 2026-12-21 (paquete es dimensión propia).
5. ~~Listas archivadas~~: resuelto el 2026-12-21 (Edwin: "los totales de compras cerradas no se mueven"). Al archivar, `archivarLista` guarda el costo y la tienda de cada producto (`costoGuardadoCentavos`, `tiendaGuardada`; `data/base_datos/montos_guardados.dart`) y una lista archivada muestra esos montos. La base de datos v7 los llenó para las compras ya terminadas.
6. ~~Editar un producto que se junta con otro~~: corregido el 2026-12-21 (RN-24): la fila que queda está tachada solo si las dos lo estaban.
7. ~~Capas~~: resuelto el 2026-12-21. Las pantallas usan la interfaz `ServicioCompraPro` del dominio (`domain/repositorios/servicio_compra_pro.dart`); `ServicioFacturacion` de `data` la implementa. Ninguna pantalla importa `data`.

### Cambios del 2026-12-20 (pedidos por Edwin)

1. **Compartir por archivo en lugar de enlace** (RN-60 a RN-67 reescritas):
   - Dominio: `reglas/archivo_lista.dart` (`ArchivoLista.revisar/codificar/decodificar`) y `entidades/lista_compartida.dart`.
   - `CasosListas.opcionesImportar/importarLista`; ya no hay partes ni grupos (la tabla `Listas` pasó a v4).
   - Android: `MainActivity.kt` recibe el archivo (VIEW/SEND `application/json`) y abre el selector (`ACTION_OPEN_DOCUMENT`) por el canal `hn.quasar504.listadecompras/archivos`; `launchMode` es `singleTask`.
   - Envío con `share_plus`, detrás de la interfaz `RepositorioArchivos` (`data/archivos/repositorio_archivos_android.dart`).
   - Se quitaron `app_links`, `archive` y `url_launcher`.
   - Probado en el emulador: abrir con la app cerrada y abierta, importar, y el menú Compartir con `Prueba compartida.json`. **Falta probar con WhatsApp en un teléfono real.**
2. **Comparador "no obtenía precios"**: la lógica estaba bien. En el teléfono de Edwin la lista tenía "Leche 1 litro" y las tiendas tenían el precio "por 1 unidad"; no son comparables (RN-34). Se agregó el aviso de unidad (RN-25, RN-42) en la lista y en el comparador, con el botón "Cambiar unidad". El comparador se recalcula al volver de cambiar la unidad o un precio.
3. **Moneda escrita**: `Moneda` es una clase con `simbolo` (`Moneda.desdeTexto`, `Moneda.defecto`). Se guarda en la clave `simboloMoneda`; si no existe, se lee el código antiguo `moneda` (HNL → L, etc.).
4. **Error corregido**: los diálogos de Ajustes y de Modo compra (presupuesto y precio pagado) desechaban su controlador antes de cerrarse y la pantalla fallaba. Ahora todos usan `pedirTexto` (`comun/dialogos.dart`), que es dueño de su controlador.

5. **Página web** (`web/`): presentación de la app y política de privacidad, con la paleta y las fuentes de la app. Si cambia lo que la app guarda, envía o pide (permisos, Pro, compartir), **actualiza la política** y su fecha. Está enlazada desde "Acerca de y créditos"; falta ponerla en Play Console.

6. **Productos solo desde el catálogo** (RN-20, RN-23, RN-29 nueva, RN-30, RN-38 nueva, RN-65):
   - En una lista ya no se crean productos: "Agregar producto" es un buscador del catálogo (`BusquedaCatalogo`, `reglas/busqueda_catalogo.dart`) con las compras frecuentes. `CasosListas.agregarProducto(listaId, productoId, formulario)`; `FormularioProducto` solo lleva cantidad y unidad.
   - Si no está, "Ese producto no está en el catálogo" con "Crear en el catálogo", que abre el formulario del catálogo (`catalogo/dialogo_producto_catalogo.dart`) con el nombre escrito y deja el producto elegido.
   - La categoría de un producto en la lista es la del catálogo; ya no se elige en la lista.
   - Catálogo: "Editar producto" en el menú de Precios (`CasosCatalogo.editarProducto`; cambia nombre y categoría en las listas activas, no en las archivadas) y cambiar el nombre de una tienda (`renombrarTienda`).
   - Importar sigue creando en el catálogo los productos que no existen y avisa cuántos (`ResultadoImportar.productosNuevos`).
   - **El documento publicado de reglas no tiene este cambio.**

7. **Sin modo compra ni precio pagado** (RN-80 a RN-88 reescritas): se borró `presentation/compra/`. La lista abierta tiene la tarjeta de presupuesto (`_TarjetaPresupuesto`: te quedan, en el carrito, falta comprar, "Si compras todo te pasas", alerta), "Agregar presupuesto" y el menú "Presupuesto", el aviso RN-84 al tachar, "Ya no alcanza" en la fila, "Deshacer" y la pantalla encendida (`wakelock_plus`) mientras la lista activa está abierta. Al terminar se muestra el resumen gastado contra presupuesto. Base de datos v5: se quitó `precioPagadoCentavos`.

8. **Flujo de Listas simplificado** (aprobado por Edwin; RN-10, RN-15, RN-16 nueva, RN-22, RN-25, RN-26, RN-28, RN-29, RN-81, RN-84, RN-85, RN-87, RN-88):
   - Mis listas: el "+" (`_MenuNuevo`, tamaño normal de 56 dp, **sin texto**) abre "Nueva lista" e "Importar lista"; se cierra al tocar fuera, con "atrás" o al cambiar de pestaña. Catálogo: solo un "+" sin texto (tooltip "Nuevo producto"). Edwin (2026-12-21): **nada de botones con texto tipo "+ Nueva lista"** y no quitar el menú. Los botones flotantes de Listas y Catálogo viven en el Scaffold de `PantallaInicio`; dentro de una pestaña quedaban escondidos detrás de la barra inferior. **Mis listas tiene dos pestañas** (Edwin, 2026-12-21; reemplaza la sección plegable): "Activas · n" y "Compradas · n" (`_SelectorVista` con la píldora verde suave, se cambian tocando o deslizando, `PageView`). Abre en Activas; el "+" solo aparece en Activas (`vistaListasProvider`); importar y la guía vuelven a Activas; terminar una compra no cambia de pestaña.
   - Tarjetas (2026-12-21): `Tarjeta` de **cristal verde menta con efecto 3D** (Edwin: no blancas; relleno `coloresApp.fondoTarjeta` de `Colores.tarjetaArriba` a `tarjetaAbajo` al 90 % con desenfoque, canto biselado `bordeTarjeta`, sombra de tres capas que baja al presionar); `TarjetaLista` con `AnilloProgreso`, total y "Te quedan"; Catálogo y grupos de la lista con el ícono de la categoría (`comun/icono_categoria.dart`). Todas las hojas inferiores van dentro de `SafeArea(top: false)` para que la última línea no quede bajo la barra de Android.
   - Lista nueva con nombre automático ("Compra del 20 dic", `Nombre.porDefectoLista`) que abre directo el buscador; el nombre se cambia tocando el título.
   - `PantallaAgregar` (reemplaza a `PantallaProducto`): buscador del catálogo, tocar agrega 1, − y + ajustan (bajar del mínimo lo quita), botón "Listo" con contador.
   - Lista abierta: una cifra grande (te quedan / te pasaste / total) con detalle al tocar; tocar la fila tacha; mantener presionado abre `hoja_producto_lista.dart` (cantidad y solo unidades compatibles, `UnidadesLista`); deslizar quita con "Deshacer"; los tachados se quedan en su lugar dentro de su categoría (Edwin, 2026-12-21: no hay grupo "En el carrito"); cada costo muestra la tienda; sin precio → "Poner precio". Ya no se ordena a mano.
   - Presupuesto en hoja inferior (`hoja_presupuesto.dart`); pasarse no muestra diálogo (rojo y vibración).
   - Botón flotante según el estado (`BotonFlotante`): Agregar / Terminar compra (todo tachado) / Repetir (archivada). Terminar es una sola hoja con el resumen.
   - **RN-16 Repetir**: `CasosListas.repetirCompra` crea una lista activa con los mismos productos sin tachar.

### Guía guiada (2026-12-21, aprobada por Edwin; RN-17)

- Reemplaza la tarjeta "Primeros pasos" (se borró `tarjeta_primeros_pasos.dart`). Sin datos precargados.
- Dominio: `reglas/guia.dart` (`Guia.pasos(RecorridoGuia)`, `saltar`, `alCancelar`, `completa`): los pasos, su texto de una línea y adónde llevan "Saltar paso" y cerrar una hoja sin guardar. `reglas/primeros_pasos.dart` decide si arranca sola la primera vez.
- Presentación (`presentation/guia/`): `CapaGuia` va en el `builder` de `MaterialApp` y oscurece todo menos el control señalado (anillo lima; solo ese control recibe toques); `MarcaGuia` marca cada control señalable; `BotonGuia` es el "?" de Mis listas (recorrido completo), Catálogo, Precios y la lista abierta; `ControlGuia` (`controlGuiaProvider`) lleva el estado. Al guardar tienda, producto o precio se llama `avisar(EventoGuia...)`.
- **El "?" abre una hoja con dos opciones** (Edwin, 2026-12-21; `guia/hoja_ayuda.dart`, `mostrarAyuda`): "¿Qué puedo hacer?" (hoja "Compra sin pasarte" con 5 pasos numerados: crea tu lista, agrega productos, pon el precio, compara, lleva tu presupuesto; y un botón ✋ para pasar a la ayuda guiada) y "Ayuda guiada" (el recorrido de esa pantalla). El tooltip del "?" es "Ayuda".
- Un paso avanza al tocar el control o cuando aparece el control del paso siguiente (así funciona con TalkBack). Si el control no se ve en 1.5 s, la burbuja se muestra sola con "Saltar paso" y "Salir".
- La primera vez arranca sola desde `PantallaInicio` y queda guardado en Ajustes (`primerosPasosTerminados`). En pruebas, las lecturas de una sola vez de la base necesitan tiempo real: usa `esperarBase` y `pantallaConGuia` (`test/ayudas/app_prueba.dart`).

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
