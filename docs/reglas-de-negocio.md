# Reglas de negocio · App de lista de compras

> Copia de las reglas de negocio publicadas en https://claude.ai/artifact/T4pFykv2w8ca69ipSNxLTQ (revisión del 2026-12-20: compartir por archivo, moneda escrita, aviso de unidad, productos solo desde el catálogo y compra en la lista sin precio pagado; flujo de Listas simplificado y repetir compra). Si hay diferencias, manda el documento publicado; actualiza esta copia cuando cambie.

2026-12-20 · Edwin Torres

## Principios generales

La app funciona sin servidor ni cuenta: todos los datos viven en el teléfono y solo salen de él cuando el usuario comparte una lista. Cada regla tiene un código (RN-xx) para citarla en el código y en las pruebas.

- **RN-01 · Datos locales.** Listas, catálogo, tiendas, precios y ajustes se guardan solo en la base de datos del teléfono.
- **RN-02 · Sin conexión.** Ninguna función requiere internet. La app nunca consulta precios en línea. La única conexión es la verificación de la compra Pro (RN-74).
- **RN-03 · Reglas en el dominio.** Toda validación y todo cálculo (totales, comparaciones, conversiones, límites) vive en la capa de dominio. La interfaz solo muestra resultados.
- **RN-04 · Dinero en enteros.** Los montos se guardan en centavos (entero), nunca en decimales de punto flotante. L 98.50 se guarda como 9850. La escala es `ESCALA_MONTO` = 100. Todos los montos usan 2 decimales, sea cual sea el símbolo de moneda (RN-50).
- **RN-05 · Valores configurables.** Todo límite, umbral o factor de conversión es una constante con nombre, y todas están en la tabla de la sección «Valores configurables». Una constante que no esté en esa tabla no debe existir en el código. Las constantes derivadas se calculan a partir de las primarias, no se escriben a mano.

## Listas

Una lista es un conjunto de productos por comprar, con nombre propio. Todos los montos se muestran en la moneda de la app (RN-50).

- **RN-10 · Nombre obligatorio.** Entre `LARGO_MIN_NOMBRE` y `LARGO_NOMBRE_LISTA` caracteres, sin espacios al inicio ni al final. Una lista nueva se crea sin preguntar el nombre, con “Compra del <día> <mes abreviado>” de hoy (por ejemplo “Compra del 20 dic”), y se abre directo en el buscador para agregar productos (RN-29). El nombre se cambia tocando el título de la lista.
- **RN-11 · Nombres repetidos.** Se permiten, pero al importar una lista con un nombre que ya existe se agrega un sufijo: “Súper de la semana (2)”. El sufijo solo aplica cuando se crea una lista nueva; al combinar con una existente (RN-65) no se usa.
- **RN-12 · Límite de listas.** Versión gratis: hasta `MAX_LISTAS_GRATIS` listas activas. Pro: sin límite. Al crear una lista en el límite se abre la hoja de Pro (RN-70) con “La versión gratis permite `MAX_LISTAS_GRATIS` listas activas. Termina o elimina una para crear otra” (Edwin, 2026-12-21). Al importar un archivo (RN-65), si ya se está en el límite y el usuario elige “agregar como lista nueva”, se rechaza con el aviso “Alcanzaste el límite de listas. Combina con una existente o elimina una”.
- **RN-13 · Progreso.** Progreso = productos marcados ÷ productos totales. Una lista vacía muestra 0 % y no se puede compartir (RN-63).
- **RN-14 · Total estimado.** Suma de los costos de los productos que tienen un precio vigente compatible en una tienda activa, usando el menor precio estimado por producto de RN-25 y la fórmula de RN-55. Si algún producto no tiene precio compatible, el total se muestra con la nota “sin precio: N productos”.
- **RN-15 · Archivar, no borrar.** Una compra se termina cuando el usuario elige “Terminar compra” (acción explícita; no se dispara por marcar todos los productos). Cuando todos los productos están tachados, la lista muestra el botón “Terminar compra”; también está en el menú de la lista. Si quedan productos sin marcar, se ofrece “Pasarlos a una lista nueva” (opción principal) o “Terminar sin ellos”. La lista nueva lleva el nombre por defecto de hoy (RN-10) y los productos pendientes con su cantidad, unidad y orden; como toda lista activa, sus costos salen de los precios que hoy tiene cada tienda (RN-25). Al pasarlos, la app lo dice en una línea: “Compra terminada. Lo que faltó está aquí, con los precios de hoy” (Edwin, 2026-12-21). Al terminar, la lista se archiva y se guarda en el historial; las listas archivadas no cuentan para RN-12. **Al terminar se guardan sus montos** (Edwin, 2026-12-21): cada producto de la lista guarda su costo y su tienda con los precios de ese día (el estimado de RN-25), y la compra terminada muestra siempre esos montos guardados; los precios que cambien después no la afectan. Un producto que no tenía precio sigue “sin precio”. Repetir (RN-16) usa los precios de hoy. Las compras que ya estaban terminadas antes de este cambio guardan los precios del día en que se actualizó la app. **Borrar una lista** (Edwin, 2026-12-21): en Mis listas, deslizar la tarjeta hacia la izquierda (en Activas o en Compradas) la quita al instante y muestra “Deshacer” durante `SEGUNDOS_DESHACER` segundos; pasado ese tiempo se borra de verdad. Si la app se cierra antes, no se borra. Borrar una lista borra solo la lista y sus filas: los productos siguen en el catálogo (para borrar un producto, RN-37). Desde el menú de la lista, “Eliminar” pide confirmación.
- **RN-16 · Repetir una compra.** Una compra terminada tiene el botón “Repetir”, que crea una lista activa nueva con los mismos productos, cantidades y unidades, sin tachar, con el nombre por defecto de RN-10. Nombre y categoría son los actuales del catálogo; los productos que ya no están en el catálogo se omiten. La lista terminada no cambia. Respeta el límite de RN-12 con el aviso de RN-12. Es de la versión Pro (RN-76).
- **RN-17 · Guía guiada.** Sin datos precargados. La guía oscurece la pantalla menos el control que el usuario debe presionar y muestra una línea de texto; solo ese control responde, y al usarlo la guía avanza al siguiente paso. Siempre se puede “Saltar paso” o “Salir”. La primera vez que se abre la app arranca sola con el recorrido completo (tienda → producto con precio → lista → tachar → “Dónde comprar”), que al final muestra para qué sirven los precios (cuánto gastará y dónde es más barato). Después está siempre disponible con el ícono “?” de Mis listas, Catálogo, Precios y la lista abierta. Al tocar “?” se ofrecen dos opciones (Edwin, 2026-12-21): “¿Qué puedo hacer?”, que resume en 5 pasos el objetivo de la app (crear la lista, agregar productos del catálogo, poner precio en cada tienda, comparar dónde sale más barato y llevar el presupuesto tachando mientras se compra), con un botón para pasar a la ayuda guiada; y “Ayuda guiada”, que inicia el recorrido de esa pantalla (en Mis listas, el recorrido completo). Con una hoja abierta (escribir y guardar) la pantalla no se oscurece; si se cierra sin guardar, la guía vuelve al paso que la abre. Los pasos que solo cambian de pantalla no se saltan. Si al abrir la app por primera vez ya hay tienda, precio y lista con productos, no arranca. Aprobada por Edwin el 2026-12-21; reemplaza la tarjeta “Primeros pasos”.

## Productos dentro de una lista

Cada producto de una lista es un producto del catálogo. En una lista no se crean productos: se eligen del catálogo (RN-29). Los productos se crean, editan y borran en el catálogo (RN-37, RN-38).

- **RN-20 · Nombre.** Entre `LARGO_MIN_NOMBRE` y `LARGO_NOMBRE_PRODUCTO` caracteres. Se compara sin mayúsculas, tildes ni espacios extra: “Plátano” y “platano ” son el mismo producto. El catálogo guarda cada producto una sola vez por nombre normalizado. El nombre se valida al crear o editar un producto en el catálogo; crear o renombrar un producto con un nombre normalizado que ya existe muestra “Ya existe el producto X”.
- **RN-21 · Cantidad.** Se guarda como entero en milésimas (`ESCALA_CANTIDAD` = 1000; 1.5 lb = 1500), igual que el dinero en centavos (RN-04): nunca como double. Rango: mayor o igual que `CANTIDAD_MIN` y hasta `MAX_CANTIDAD_MILESIMAS`. Admite hasta `MAX_DECIMALES_CANTIDAD` decimales solo en unidades de peso o volumen (`UNIDADES_PESO_VOLUMEN`); en `UNIDADES_ENTERAS` debe ser entera (1.5 unidades no). Si un producto pasa de una unidad de peso o volumen a unidad o paquete, no se redondea: se pide la cantidad de nuevo con el aviso “Escribe la cantidad en <unidad>”.
- **RN-22 · Unidad.** Una de `UNIDADES_VALIDAS`: unidad, lb, kg, litro, galón, paquete. En la lista solo se ofrecen las unidades que se pueden convertir desde la presentación del producto (RN-34): un producto en lb se pide en lb o kg; en litro, en litro o galón; en unidad, solo en unidad; en paquete, solo en paquete. Por defecto, la última usada con ese producto si es compatible; si no, la de la presentación. Una unidad incompatible se rechaza con “<producto> se vende por <unidad>”. (Edwin, 2026-12-21.)
- **RN-23 · Categoría.** Una de `CATEGORIAS_VALIDAS` (la lista ordenada de RN-28, incluida “Otros”). Es la del producto en el catálogo. En la lista no se cambia: se cambia editando el producto en el catálogo (RN-38).
- **RN-24 · Duplicados en la misma lista.** Si el producto ya está con la misma unidad, se suma la cantidad; la fila conserva su orden (RN-28). Con otra unidad, se agrega como fila aparte con orden nuevo (último + 1). Lo mismo pasa al editar una fila y dejarla con la unidad de otra fila del mismo producto: las dos se juntan en la otra fila, que conserva su orden. La fila que resulta queda tachada solo si las dos ya estaban tachadas; si una parte sigue pendiente, la fila queda pendiente (así lo que falta comprar nunca se esconde como comprado).
- **RN-25 · Precio estimado desde tiendas.** La app no guarda ni solicita un precio manual por producto de la lista. Para cada producto se toma el menor precio por unidad base entre los precios vigentes de las tiendas activas que sean convertibles a la unidad de la lista (RN-34 y RN-35). Se calcula el costo para la cantidad de la lista y se redondea según RN-55. El estimado se deriva de los precios actuales del catálogo cada vez que se consulta la lista; si cambian los precios de tienda, el estimado cambia. Si no hay precio en ninguna tienda activa, el producto queda sin estimado. Como todos los precios de un producto están en su presentación y la lista solo admite unidades compatibles (RN-22, RN-34), ya no puede haber precios en otra dimensión: el antiguo aviso de unidad se quitó (Edwin, 2026-12-21). Nunca se convierte entre dimensiones. Junto al costo se muestra el nombre de la tienda de donde sale ese precio. Un producto sin precio muestra “Poner precio”, que abre ese producto en el catálogo.

- **RN-26 · Marcar.** Marcar o desmarcar no cambia el costo estimado ni la cantidad. Los estimados pueden cambiar cuando cambian los precios de tienda (RN-25). Un producto marcado se tacha y se queda en su lugar, dentro de su categoría (Edwin, 2026-12-21: no hay grupo “En el carrito”).
- **RN-27 · Sugerencias.** “Compras frecuentes” muestra los `MAX_SUGERENCIAS` productos más agregados en los últimos `DIAS_FRECUENTES` días que no están ya en la lista. “Más agregados” cuenta en cuántas listas se agregó el producto: subir la cantidad en la misma lista no cuenta otra vez. Empates: primero el agregado más reciente y luego por nombre (Edwin, 2026-12-21).
- **RN-28 · Orden en la lista.** Los productos se agrupan por categoría, en el orden fijo de `CATEGORIAS_VALIDAS`: Frutas y verduras, Lácteos y huevos, Carnes, Granos y despensa, Limpieza, Otros. En cada categoría van todos sus productos, pendientes y marcados (RN-26). Dentro de cada grupo se ordenan por el campo `orden`, un entero que se asigna al agregar (último + 1). No se reordenan a mano. Marcar o desmarcar no mueve el producto. Los productos importados (RN-65) entran en el orden en que vienen en el archivo; si combinan con uno existente (RN-66), conservan el orden del existente.
- **RN-29 · Agregar a una lista.** “Agregar” muestra un buscador del catálogo y las compras frecuentes (RN-27). El buscador queda abierto: tocar un producto lo agrega con cantidad 1 en su unidad por defecto (RN-22); si ya está, se ajusta con − y + en la misma fila (bajar de la cantidad mínima lo quita de la lista). “Listo” vuelve a la lista. La cantidad y la unidad se cambian después desde la lista (RN-87). Si el catálogo está vacío o la búsqueda no encuentra el producto, la app dice “Ese producto no está en el catálogo” con el botón “Crear en el catálogo”, que abre el formulario de producto nuevo del catálogo con el nombre ya escrito; al guardarlo, el producto se agrega a la lista.

## Catálogo, tiendas y precios

El catálogo guarda cada producto una sola vez, y cada producto puede tener un precio por tienda. Los precios los anota el usuario.

**Estructura:** `Tienda` (nombre) ← `Precio` (producto, tienda, monto en centavos, cantidad y unidad de la presentación, fecha) → `Producto` (nombre, categoría, unidad por defecto).

- **RN-30 · Tiendas.** Nombre entre `LARGO_MIN_NOMBRE` y `LARGO_NOMBRE_TIENDA` caracteres, único (sin distinguir mayúsculas ni tildes). Se puede cambiar el nombre de una tienda, con la misma validación. Borrar una tienda borra sus precios vigentes y su historial de precios, con confirmación.
- **RN-31 · Un precio vigente por producto y tienda.** Anotar un precio nuevo reemplaza al anterior; el anterior pasa al historial de precios.
- **RN-32 · Monto válido.** Mayor o igual que `MONTO_MIN` y hasta `MAX_MONTO_CENTAVOS` en la moneda de la app (RN-50).
- **RN-33 · Precio viejo.** Un precio con más de `DIAS_PRECIO_VIEJO` días se marca “viejo”. Se sigue usando, pero el comparador lo señala. Cambiar `DIAS_PRECIO_VIEJO` aplica retroactivamente a todos los precios guardados.
- **RN-34 · Presentación (Edwin, 2026-12-21).** La presentación es parte del producto: se pone al crearlo o editarlo en el catálogo. Tiene cantidad (por defecto 1; entero en milésimas, mayor o igual que `CANTIDAD_MIN` y hasta `MAX_CANTIDAD_MILESIMAS`, con las reglas de decimales de RN-21) y unidad (una de `UNIDADES_VALIDAS`). Ejemplos: “Manzana · 1 lb”, “Leche · 1 litro”, “Huevos · 30 unidad”. Un precio de tienda es **solo el monto**, siempre por la presentación del producto: la hoja del precio pide solo la tienda y el precio, y muestra “por 1 lb”. Cada precio guarda la presentación con la que se anotó (para el historial). Si una tienda vende otra presentación (bolsa de 5 lb), se anota el precio equivalente o se crea otro producto. Para comparar se calcula el precio por unidad base: libra para peso, litro para volumen, unidad para lo demás. De kg a lb se **divide** entre `KG_POR_LB` (0.45359237, exacto); de galón a litro se multiplica por `LITROS_POR_GALON` (3.785411784, exacto). Así todo factor es un decimal finito y RN-55 se cumple sin redondeos intermedios. El precio por unidad base nunca se redondea ni se guarda: sirve solo para ordenar y se redondea únicamente al mostrarlo (RN-55).
- **RN-35 · Sin conversión posible.** Hay cuatro dimensiones: peso (lb, kg), volumen (litro, galón), unidad y paquete. Paquete es una dimensión propia: no se compara ni se convierte con unidad. Nunca se convierte entre dimensiones.
- **RN-36 · Más barato.** El “desde” del catálogo es el precio por unidad base más bajo entre los precios cuya unidad sea de la misma dimensión que la unidad por defecto del producto (peso con peso, volumen con volumen, unidad con unidad, paquete con paquete). Los precios de otra dimensión no entran en el “desde”. En empate gana el precio más reciente.
- **RN-37 · Borrar un producto del catálogo.** Los productos solo se borran en el Catálogo. Si el producto está en alguna lista activa, no se puede borrar: la app dice en qué listas está. En la lista del Catálogo, deslizar la fila hacia la izquierda lo borra con “Deshacer” durante `SEGUNDOS_DESHACER` segundos (como RN-15); si está en una lista activa, la fila vuelve a su lugar con el aviso (Edwin, 2026-12-21). Desde la pantalla del producto, “Borrar producto” pide confirmación. Si solo está en listas archivadas, se puede borrar con confirmación; en el historial queda su nombre como texto. Borrarlo borra también sus precios y su historial de precios.
- **RN-38 · Editar un producto del catálogo.** Se pueden cambiar el nombre (RN-20), la categoría (RN-23) y la presentación (RN-34). El cambio de nombre y de categoría se ve en las listas activas; las listas archivadas conservan el nombre y la categoría que tenían (RN-37). Si cambia la presentación, cada precio vigente pasa al historial y: si la unidad nueva es de la misma dimensión (de 1 lb a 5 lb o a 1 kg), el precio se recalcula solo a la presentación nueva y sigue vigente (RN-55: se redondea una sola vez); si es de otra dimensión (de lb a unidad), la tienda queda sin precio. Antes, la app avisa y pide confirmar: “Los precios de 3 tiendas están en otra unidad y pasarán al historial”. En las listas activas, los productos con una unidad que ya no es compatible pasan a la unidad nueva; si esa unidad no admite decimales, la cantidad sube al entero siguiente. (Edwin, 2026-12-21.)
- **Datos anteriores (migración, 2026-12-21).** Al actualizar la app, cada producto toma como presentación “1 + su unidad por defecto”. Los precios en otra unidad de la misma dimensión se convierten (“L 110 por 5 lb” pasa a “L 22.00 por 1 lb”); los de otra dimensión pasan al historial.

## Comparador de precios

El comparador recomienda una tienda solo si tiene precio para todos los productos de la lista; repartir la compra se sugiere solo si ahorra más que el mínimo configurado.

**Cálculo, paso a paso:**

1. Para cada producto de la lista y cada tienda, buscar el precio vigente y llevarlo a la cantidad y unidad de la lista (RN-34). Ejemplo: la lista pide 2 lb y la tienda vende a L 45.00 la lb → L 90.00. Si la unidad del precio no es convertible a la unidad de la lista (RN-35), ese precio cuenta como faltante para esa tienda (RN-40).
2. Redondear cada costo al centavo, una sola vez (RN-55).
3. **En un solo lugar:** sumar por tienda. Las tiendas completas (precio para todos los productos) se ordenan de menor a mayor total.
4. **Repartido:** buscar la mejor combinación de hasta MAX_TIENDAS_REPARTIR tiendas con el procedimiento de RN-44.
5. Mostrar el resultado según las reglas de abajo.

- **RN-40 · Solo tiendas completas ganan.** Una tienda a la que le falta algún precio se muestra aparte, con su total parcial, la cuenta “N de M precios” y los productos que faltan. Nunca sale como “más barato”. Un precio en unidad no convertible a la de la lista cuenta como faltante.
- **RN-41 · Sin tiendas completas.** Se muestra la tienda con más precios y el aviso “Ninguna tienda tiene todos los precios”. En empate de número de precios gana la de menor total parcial; si sigue el empate, la de precios más recientes; luego alfabético.
- **RN-42 · Productos sin ningún precio.** Se excluyen de todos los totales y se listan como “sin precio en ninguna tienda”.
- **RN-43 · Ahorro mínimo para repartir.** “Repartido” se recomienda solo si ahorra más de `AHORRO_MINIMO_REPARTIR` frente a la mejor tienda completa. Con menos, se muestra pero sin recomendarlo. Si no hay tienda completa (RN-41), el reparto se muestra siempre sin recomendarlo y con el aviso “Ninguna tienda tiene todos los precios”.
- **RN-44 · Máximo de tiendas al repartir.** Se prueban todas las combinaciones de 1 a `MAX_TIENDAS_REPARTIR` tiendas entre las que tienen al menos un precio de la lista; si hay más de `MAX_TIENDAS_EVALUADAS`, solo las `MAX_TIENDAS_EVALUADAS` con más precios de la lista (empate: alfabético). Los productos se recorren en el orden de RN-28. En cada combinación, cada producto va a su tienda más barata dentro de la combinación; si dos empatan, a la que ya tenga más productos asignados y, si sigue el empate, a la primera alfabéticamente. Se descarta toda combinación a la que le falte precio para algún producto (sin contar los de RN-42). Gana la de menor total; en empate, la de menos tiendas; luego la de fecha promedio de precios más reciente; luego la que, con sus nombres ordenados alfabéticamente, va primero. Mismos datos dan siempre el mismo resultado. `MAX_TIENDAS_REPARTIR` solo se puede ajustar entre `MIN_TIENDAS_REPARTIR` y `MAX_TIENDAS_REPARTIR_PERMITIDO`.
- **RN-45 · Precios viejos.** Si el resultado usa algún precio viejo (RN-33) se muestra cuántos y se ofrece revisarlos.
- **RN-46 · Empates.** Entre totales iguales gana la tienda con precios más recientes; si siguen iguales, orden alfabético.
- **RN-47 · Qué productos entran.** Por defecto, todos los de la lista. Si ya hay productos marcados, se ofrece comparar solo los pendientes; el usuario elige y la app recuerda la elección solo durante esa sesión de comparación. “Tienda completa” (RN-40) se evalúa siempre contra el conjunto de productos que se está comparando: si el usuario elige solo pendientes, completa es la que tiene precio para todos los pendientes.

## Moneda y cálculo

La app usa un solo símbolo de moneda, que escribe el usuario, y solo sirve para mostrarlo: no hay tasas de cambio ni conversiones.

- **RN-50 · Moneda de la app.** Un solo símbolo para toda la app, `SIMBOLO_DEFECTO` (L, lempira) por defecto. El usuario lo escribe en Ajustes: de 1 a `LARGO_MAX_SIMBOLO` caracteres, sin espacios ni dígitos (por ejemplo L, $, Q, C$, ₡, Lps). Si no cumple, se rechaza con “Escribe un símbolo de 1 a 4 caracteres, sin espacios ni números”. Todos los montos (precios, totales, presupuesto, ahorro) se muestran con el formato de RN-53.
- **RN-51 · Sin moneda por precio.** Los montos se guardan solo como centavos; no guardan moneda propia. Todos los precios del catálogo y de las listas se entienden en la moneda de la app.
- **RN-52 · Cambiar la moneda.** Solo cambia el símbolo: ningún monto se convierte ni se modifica. Antes de cambiarla se avisa “Los precios guardados no se convierten; solo cambia el símbolo” y se pide confirmar.
- **RN-53 · Formato de montos.** Todo monto que se muestra lleva el símbolo de la moneda (RN-50), un espacio, coma como separador de miles y siempre `DECIMALES_MONTO` decimales con punto: “L 1,250.00”, “L 98.00”, “US$ 3.80”. Esto aplica a precios, totales, presupuesto, ahorro, avisos y resúmenes. Un monto negativo se muestra sin signo, con palabras que dicen el sentido (“Te pasaste por L 150.00”). Al escribir un monto, el campo acepta hasta 2 decimales y al salir del campo lo muestra con 2 (“110” → “110.00”).
- **RN-55 · Cálculo.** El costo de cada producto se calcula en un solo paso: precio × (cantidad de la lista ÷ cantidad de la presentación, ambas en la misma unidad base). Todo el cálculo usa aritmética decimal exacta (nunca double) y se redondea una sola vez, al final, al centavo y mitad hacia arriba. Ningún valor redondeado para mostrar (por ejemplo el precio por unidad) vuelve a entrar en un cálculo. Los totales suman los costos ya redondeados de cada producto, para que coincidan con lo que se ve en pantalla.
- **RN-56 · Idioma (Edwin, 2026-12-21).** La app está en español e inglés. La primera vez usa el idioma del teléfono: español si el teléfono está en español; inglés en cualquier otro caso (también si está en un tercer idioma). En Ajustes, la opción “Idioma” permite elegir Español o English, y la elección se guarda en el teléfono y desde ahí manda sobre el idioma del teléfono. Los nombres que escribe el usuario (listas, productos, tiendas) no se traducen. El idioma no cambia montos, moneda ni el formato del dinero (RN-53), ni las listas compartidas (RN-60).
- **RN-57 · Apariencia (Edwin, 2026-12-21).** La app tiene modo claro y modo oscuro. Si el usuario no elige, sigue el modo del teléfono y cambia sola cuando el teléfono cambia (por ejemplo, con el modo oscuro automático de noche). En Ajustes, “Apariencia” ofrece Automático (el del teléfono), Claro y Oscuro; la elección se guarda y manda sobre el teléfono. El splash es siempre oscuro. El modo oscuro usa fondo verde bosque, tarjetas de cristal verde oscuro, hojas verde oscuro, texto blanco verdoso y la misma lima; el texto mantiene contraste ≥ 4.5:1.
- **RN-58 · Acerca de y créditos (2026-12-21).** Desde Ajustes, “Acerca de” muestra el nombre y la versión de la app (y si es Gratis o Pro), quién la hizo (Edwin Torres), las fuentes Inter y Space Grotesk con su licencia SIL Open Font License y los íconos Material Icons con su licencia Apache 2.0, el correo de contacto y la política de privacidad. El correo y la política se abren en la app de correo y en el navegador del teléfono (es lo único que puede usar internet, y solo si el usuario lo toca; RN-02). “Licencias” muestra el texto completo de las licencias de la app.

## Compartir por archivo

Al compartir, la lista viaja completa dentro de un archivo JSON que el usuario envía por WhatsApp (o cualquier app, desde el menú Compartir de Android); quien lo recibe obtiene una copia, no una lista sincronizada. No hay servidor ni enlaces.

- **RN-60 · Qué se comparte.** Nombre de la lista y, por producto: nombre, cantidad (en milésimas, entero), unidad y categoría. No viajan montos, moneda, precios estimados, precios por tienda, las marcas de “comprado” ni ids internos.
- **RN-61 · Formato.** Un archivo JSON sin comprimir con un campo de versión (`v`: `VERSION_ARCHIVO`), llamado “<nombre de la lista>.json”. Se envía con el menú Compartir de Android, acompañado del texto “Abre este archivo con la app Lista de compras”.
- **RN-62 · Límites.** Hasta `MAX_PRODUCTOS_ARCHIVO` productos y `MAX_TAMANO_ARCHIVO` de tamaño. La lista viaja siempre en un solo archivo.
- **RN-63 · Qué listas se pueden compartir.** Una lista vacía no se puede compartir (RN-13). Una lista con más de `MAX_PRODUCTOS_ARCHIVO` productos tampoco se comparte completa: la app avisa “Esta lista tiene N productos; se pueden compartir hasta 150” y, si los pendientes caben, ofrece compartir solo los pendientes. Nunca recorta la lista sin avisar.
- **RN-64 · Validar al recibir.** Mensaje ante un archivo inválido: “Este archivo no es una lista válida”. La app nunca se cierra por un archivo inválido. Se rechaza el archivo si:
  - pesa más de `MAX_TAMANO_ARCHIVO`, no es JSON o la versión no se conoce;
  - la lista está vacía o tiene más de `MAX_PRODUCTOS_ARCHIVO` productos;
  - el nombre de la lista rompe RN-10, o algún producto rompe RN-20, RN-21, RN-22 o RN-23.

  Los campos que la app no conoce (por ejemplo una moneda o un precio de versiones anteriores) se ignoran.
- **RN-65 · Importar.** El archivo se abre tocándolo en WhatsApp y eligiendo “Lista de compras”, o con el botón “Importar lista” de Mis listas, que abre el selector de archivos de Android. Antes de importar se muestra el nombre y el número de productos, y el usuario elige: agregar como lista nueva o combinar con una existente. Si ya se está en el límite de listas (RN-12), “agregar como lista nueva” se rechaza con el aviso de RN-12. Los productos importados entran en el orden del archivo. Es el único caso en que se crean productos fuera de la pantalla del catálogo: si un producto del archivo no existe en el catálogo local (mismo nombre normalizado, RN-20), se crea en el catálogo con el nombre, la categoría y la unidad del archivo. Si ya existe, se usan su nombre y su categoría del catálogo (RN-23). Al terminar, si se crearon productos, la app avisa “Se agregaron N productos nuevos a tu catálogo. Ponles precio para compararlos”.
- **RN-66 · Al combinar.** Se aplica RN-24: mismo producto y unidad suma cantidades; si no, fila aparte. Los productos combinados conservan el orden del existente (RN-28).
- **RN-67 · Precios recibidos.** El archivo no incluye precios. Los productos importados usan, si existen, los precios vigentes compatibles del catálogo local por tienda (RN-25). Los precios por tienda de quien comparte no se importan ni se mezclan con los precios locales.

## Presupuesto y compra

Cada lista puede tener un presupuesto. La compra se hace en la misma lista abierta: el usuario tacha lo que va echando al carrito y la app lleva la cuenta y avisa antes de pasarse, pero nunca impide agregar un producto. No hay una pantalla aparte de “modo compra” ni se pide el precio pagado: los precios son los de las tiendas (RN-25).

- **RN-80 · Presupuesto.** Opcional, uno por lista, en centavos, entre `MONTO_MIN` y `MAX_MONTO_CENTAVOS`. Se pone, cambia o quita (vacío) desde la lista abierta, en cualquier momento, también durante la compra. Una lista sin presupuesto no muestra avisos de presupuesto.
- **RN-81 · Cuentas.** El presupuesto es el dinero que el comprador lleva; lo ingresa y cambia independientemente de los precios. Cada costo es el estimado de RN-25. “Comprado” = suma de los costos de los productos tachados. “Falta comprar” = suma de los no tachados. “Te quedan” = presupuesto − comprado; si es negativo se muestra “Te pasaste por”. La lista muestra una sola cifra grande: “Te quedan” si hay presupuesto, o “Total” (RN-14) si no lo hay. El detalle (comprado, falta comprar, sin precio) se ve al tocarla.
- **RN-82 · Sin precio pagado.** Tachar un producto solo lo marca: la app no pide ni guarda lo que costó. Si un precio cambió, se actualiza en el catálogo (RN-31).
- **RN-83 · Productos sin precio.** Un producto sin precio estimado compatible (RN-25) no suma en las cuentas, y se muestra “+ N sin precio” con el aviso “El presupuesto no incluye N productos sin precio”.
- **RN-84 · Aviso al pasarse.** Si al tachar un producto “Comprado” supera el presupuesto, el producto se tacha igual: la cifra y la barra cambian al color de alerta, el teléfono vibra y se muestra “Te pasaste por L X”. Para no llevarlo, se toca otra vez. La app avisa, nunca bloquea ni pregunta.
- **RN-85 · Aviso anticipado.** Si “Comprado” + “Falta comprar”, calculado con los estimados actuales de RN-25, supera el presupuesto, se muestra “Si compras todo te pasas por L X”. Cada producto pendiente cuyo costo sea mayor que “Te quedan” se marca “Ya no alcanza”.
- **RN-86 · Cerca del límite.** Cuando “Te quedan” es igual o menor que `PORCENTAJE_AVISO_PRESUPUESTO` del presupuesto, la cifra y la barra cambian al color de alerta.
- **RN-87 · Comprar en la lista.** Tocar la fila de un producto lo tacha o destacha (área táctil de al menos `TAMANO_MIN_CASILLA`). Tachar no muestra “Deshacer”: se deshace tocando otra vez. Mantener presionado abre la hoja para cambiar cantidad (RN-21) y unidad (RN-22) o quitar el producto. Deslizar la fila quita el producto, con “Deshacer” durante `SEGUNDOS_DESHACER` segundos. La pantalla no se apaga mientras una lista activa está abierta. Tachar es marcar (RN-26).
- **RN-88 · Al terminar la compra.** Una sola hoja con el resumen: “Gastaste” (la suma estimada de lo tachado, RN-81) y, si hay presupuesto, “Te sobraron” o “Te pasaste”. Si quedan pendientes, la misma hoja ofrece las dos opciones de RN-15. El resumen queda en el historial con su fecha.

## Resumen de compras (panel)

Una pestaña “Resumen” en el menú inferior (Listas · Catálogo · Resumen · Ajustes) con métricas de los datos guardados en el teléfono. Los montos son estimados (RN-81: no hay precio pagado) y salen de las compras terminadas, con los montos guardados al terminarlas (RN-15). (Edwin, 2026-12-21.)

- **RN-90 · Qué cuenta.** Una compra terminada cuenta en el mes de su fecha de término. Su gasto es la suma de los costos guardados de los productos tachados (lo mismo que “Gastaste” en RN-88). Las métricas usan los últimos `MESES_PANEL` meses, contando el actual. Una compra borrada (RN-15) deja de contar. Sin compras terminadas, el panel muestra un estado vacío que explica que aparecerá al terminar la primera compra.
- **RN-91 · Gasto del mes.** Cifra grande: lo gastado este mes. Debajo, cuánto más o menos que el mes pasado en porcentaje (redondeado al entero, mitad hacia arriba, con flecha ↑ o ↓; sin porcentaje si el mes pasado fue 0) y cuántas compras del mes con presupuesto quedaron dentro de él (“2 de 3 dentro del presupuesto”). Gratis.
- **RN-92 · Gasto por mes.** Barras de los últimos `MESES_PANEL` meses, de la más vieja a la actual; un mes sin compras es una barra en 0. Al tocar una barra se ve su monto. Gratis.
- **RN-93 · Gasto por categoría.** Barras horizontales con lo gastado en cada categoría (RN-28) en los últimos `MESES_PANEL` meses, de mayor a menor, con su porcentaje del total; las categorías en 0 no se muestran. Pro.
- **RN-94 · Precios que cambiaron.** Para cada producto y tienda activa con historial (RN-31), compara el precio vigente con el anterior, por unidad base (RN-34) y solo si son de la misma dimensión. Cuenta solo si el precio vigente es de los últimos `MESES_PANEL` meses y cambió. Muestra las `MAX_CAMBIOS_PRECIO` subidas y bajadas más grandes en porcentaje (redondeado al entero), con producto, tienda y flecha. Empates: el cambio más reciente y luego el nombre. Pro.
- **RN-95 · Tiendas que más convienen.** Para cada producto con precio vigente en al menos 2 tiendas activas, gana la tienda con el menor precio por unidad base (RN-34); si hay empate en el menor, no gana ninguna. Barras con cuántos productos gana cada tienda, de mayor a menor (empate: nombre). Pro.
- **RN-96 · Lo que más compras.** Los `MAX_MAS_COMPRADOS` productos tachados en más compras terminadas de los últimos `MESES_PANEL` meses, con el número de compras. Empates: el nombre. Pro.
- **RN-97 · Presentación.** En la versión gratis, las métricas de Pro se ven como una tarjeta con su título y la etiqueta “PRO” (sin datos inventados); al tocarla se abre la hoja de Pro (RN-70). Las cifras cuentan desde 0 y las barras crecen al aparecer; con “reducir movimiento” se muestran quietas. Cada gráfico tiene una descripción para TalkBack con sus valores. Los colores salen del tema (RN-57); subir y bajar llevan flecha y texto, no solo color.

## Versión gratis y Pro

La versión gratis permite 2 listas, 50 productos y comparar entre 2 tiendas en un solo lugar; Pro quita los límites y desbloquea repetir, compartir y el reparto entre tiendas (Edwin, 2026-12-21; el límite de productos subió de 20 a 50 el mismo día para que alcance una compra semanal completa).

| Función | Gratis | Pro |
|---|---|---|
| Listas activas | Hasta `MAX_LISTAS_GRATIS` (RN-12) | Ilimitadas |
| Productos en el catálogo | Hasta `MAX_PRODUCTOS_GRATIS` (RN-75) | Ilimitados |
| Tiendas activas | Hasta `MAX_TIENDAS_GRATIS` | Ilimitadas |
| Presupuesto y compra en la lista | Sí | Sí |
| Comparador “En un solo lugar” | Sí | Sí |
| Comparador “Repartido” y sus ajustes | Bloqueado, muestra el ahorro (RN-73) | Sí |
| Repetir una compra terminada | No (RN-76) | Sí |
| Compartir una lista | No (RN-77) | Sí |
| Importar una lista | Sí, dentro de los límites (RN-77) | Sí |
| Resumen: gasto del mes y gasto por mes (RN-91, RN-92) | Sí | Sí |
| Resumen: categorías, precios que cambiaron, tiendas y lo que más compras (RN-93 a RN-96) | Se ve con “PRO” (RN-97) | Sí |

El historial de precios se guarda (RN-31), pero no tiene pantalla: no se ofrece como función de Pro hasta que exista (Edwin, 2026-12-21).

- **RN-70 · Una sola fuente de verdad.** Todo límite de la versión gratis se consulta en el dominio con el estado Pro (RN-74); la interfaz nunca decide por su cuenta qué está bloqueado. En la versión gratis, las opciones de Pro se ven con la etiqueta “PRO” (no se esconden). Al tocarlas, o al llegar a un límite, se abre una hoja corta con una línea que dice qué es de Pro, el botón “Pasarme a Pro” (compra con Google Play) y “Ahora no”.
- **RN-71 · Tiendas en gratis.** Hasta `MAX_TIENDAS_GRATIS` tiendas activas. Al intentar crear una más se muestra “La versión gratis compara hasta 2 tiendas. Pásate a Pro para agregar más”.
- **RN-72 · Bajar de Pro a gratis.** No se borra nada.
  - Tiendas: si hay más de `MAX_TIENDAS_GRATIS`, el usuario elige cuáles quedan activas; mientras no elige, quedan las que tienen más precios (empate: alfabético). Las inactivas conservan sus precios, pero no entran en el “desde” (RN-36), en RN-25 ni en el comparador.
  - Listas: las que pasen de `MAX_LISTAS_GRATIS` se conservan y se pueden usar, pero no se crean ni importan listas nuevas hasta estar por debajo del límite.
  - Productos: los que pasen de `MAX_PRODUCTOS_GRATIS` se conservan y se pueden usar en las listas, pero no se crean nuevos hasta estar por debajo del límite.
  - Al volver a Pro, todo se reactiva tal como estaba.

- **RN-73 · “Repartido” bloqueado.** En la versión gratis el comparador igual calcula el reparto (RN-44) y, si ahorra más de `AHORRO_MINIMO_REPARTIR`, muestra solo el ahorro: “Repartiendo ahorrarías L 47.00 · Pro”. El detalle de qué comprar en cada tienda queda oculto.
- **RN-75 · Catálogo en gratis.** Hasta `MAX_PRODUCTOS_GRATIS` productos en el catálogo. Con el límite lleno, crear un producto (desde el Catálogo o desde “Agregar producto”) abre la hoja de Pro: “La versión gratis permite 50 productos en el catálogo”. Al importar (RN-65), si los productos nuevos de la lista no caben, no se importa nada: “La lista trae productos que no caben: la versión gratis permite 50 productos en el catálogo”.
- **RN-76 · Repetir en gratis.** En una compra terminada, el botón “Repetir” se ve con “PRO”; al tocarlo se abre la hoja de Pro: “Repetir compras es de la versión Pro”.
- **RN-77 · Compartir e importar en gratis.** “Compartir lista” se ve con “PRO”; al tocarlo se abre la hoja de Pro: “Compartir listas es de la versión Pro”. Importar sí se puede en la versión gratis (quien recibe una lista por WhatsApp puede abrirla), respetando RN-12 y RN-75.
- **RN-74 · Estado Pro.** Se compra con Google Play Billing. El estado se guarda en el teléfono y se verifica con Google Play cuando hay conexión; sin conexión se respeta el último estado verificado. Es la única excepción a RN-02, y ninguna función depende de que esa verificación responda.

## Valores configurables

Estos son los valores iniciales; cada uno es una constante en la capa de dominio y los marcados como ajuste se pueden cambiar desde Ajustes. Las constantes marcadas como derivadas se calculan a partir de las primarias.

| Constante | Valor inicial | Regla | ¿Ajuste del usuario? |
|---|---|---|---|
| `ESCALA_MONTO` | 100 (centavos) | RN-04 | No |
| `DECIMALES_MONTO` | Derivada: log10(`ESCALA_MONTO`) = 2 | RN-53 | No |
| `LARGO_MIN_NOMBRE` | 1 carácter | RN-10, RN-20, RN-30 | No |
| `LARGO_NOMBRE_LISTA` | 40 caracteres | RN-10 | No |
| `MAX_LISTAS_GRATIS` | 2 | RN-12, RN-72 | No |
| `MAX_PRODUCTOS_GRATIS` | 50 | RN-75, RN-72 | No |
| `LARGO_NOMBRE_PRODUCTO` | 50 caracteres | RN-20 | No |
| `ESCALA_CANTIDAD` | 1000 (milésimas) | RN-21 | No |
| `MAX_DECIMALES_CANTIDAD` | Derivada: log10(`ESCALA_CANTIDAD`) = 3 | RN-21 | No |
| `CANTIDAD_MIN` | 1 (milésima) | RN-21, RN-34 | No |
| `MAX_CANTIDAD_MILESIMAS` | 999000 (999 en milésimas) | RN-21, RN-34 | No |
| `UNIDADES_PESO_VOLUMEN` | lb, kg, litro, galón | RN-21 | No |
| `UNIDADES_ENTERAS` | unidad, paquete | RN-21 | No |
| `UNIDADES_VALIDAS` | Derivada: `UNIDADES_PESO_VOLUMEN` ∪ `UNIDADES_ENTERAS` | RN-22 | No |
| `CATEGORIAS_VALIDAS` | Frutas y verduras, Lácteos y huevos, Carnes, Granos y despensa, Limpieza, Otros (en este orden) | RN-23, RN-28 | No |
| `DIAS_FRECUENTES` | 60 | RN-27 | No |
| `MAX_SUGERENCIAS` | 8 | RN-27 | No |
| `LARGO_NOMBRE_TIENDA` | 40 caracteres | RN-30 | No |
| `MONTO_MIN` | 1 (centavo) | RN-32, RN-80 | No |
| `MAX_MONTO_CENTAVOS` | 99999999 (999,999.99) | RN-32, RN-80 | No |
| `DIAS_PRECIO_VIEJO` | 30 | RN-33 | Sí |
| `KG_POR_LB` | 0.45359237 (exacto; de kg a lb se divide) | RN-34 | No |
| `LITROS_POR_GALON` | 3.785411784 (exacto) | RN-34 | No |
| `AHORRO_MINIMO_REPARTIR` | 4000 (centavos) | RN-43, RN-73 | Sí |
| `MIN_TIENDAS_REPARTIR` | 1 | RN-44 | No |
| `MAX_TIENDAS_REPARTIR` | 3 | RN-44 | Sí (de `MIN_TIENDAS_REPARTIR` a `MAX_TIENDAS_REPARTIR_PERMITIDO`) |
| `MAX_TIENDAS_REPARTIR_PERMITIDO` | 4 | RN-44 | No |
| `MAX_TIENDAS_EVALUADAS` | 30 | RN-44 | No |
| `SIMBOLO_DEFECTO` | L (lempira) | RN-50 | Sí (se escribe) |
| `LARGO_MAX_SIMBOLO` | 4 caracteres | RN-50 | No |
| `VERSION_ARCHIVO` | 1 | RN-61, RN-64 | No |
| `MAX_PRODUCTOS_ARCHIVO` | 150 | RN-62, RN-63, RN-64 | No |
| `MAX_TAMANO_ARCHIVO` | 100 KB (102400 bytes) | RN-62, RN-64 | No |
| `MAX_TIENDAS_GRATIS` | 2 | RN-71, RN-72 | No |
| `PORCENTAJE_AVISO_PRESUPUESTO` | 10 % | RN-86 | No |
| `TAMANO_MIN_CASILLA` | 48 px | RN-87 | No |
| `SEGUNDOS_DESHACER` | 5 | RN-15, RN-37, RN-87 | No |
| `MESES_PANEL` | 6 | RN-90 a RN-96 | No |
| `MAX_CAMBIOS_PRECIO` | 3 | RN-94 | No |
| `MAX_MAS_COMPRADOS` | 5 | RN-96 | No |
