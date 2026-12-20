# Reglas de negocio · App de lista de compras

> Copia de las reglas de negocio publicadas en https://claude.ai/artifact/T4pFykv2w8ca69ipSNxLTQ (revisión del 2026-12-20: compartir por archivo, moneda escrita, aviso de unidad y productos solo desde el catálogo). Si hay diferencias, manda el documento publicado; actualiza esta copia cuando cambie.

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

- **RN-10 · Nombre obligatorio.** Entre `LARGO_MIN_NOMBRE` y `LARGO_NOMBRE_LISTA` caracteres, sin espacios al inicio ni al final.
- **RN-11 · Nombres repetidos.** Se permiten, pero al importar una lista con un nombre que ya existe se agrega un sufijo: “Súper de la semana (2)”. El sufijo solo aplica cuando se crea una lista nueva; al combinar con una existente (RN-65) no se usa.
- **RN-12 · Límite de listas.** Versión gratis: hasta `MAX_LISTAS_GRATIS` listas activas. Pro: sin límite. Al importar un archivo (RN-65), si ya se está en el límite y el usuario elige “agregar como lista nueva”, se rechaza con el aviso “Alcanzaste el límite de listas. Combina con una existente o elimina una”.
- **RN-13 · Progreso.** Progreso = productos marcados ÷ productos totales. Una lista vacía muestra 0 % y no se puede compartir (RN-63).
- **RN-14 · Total estimado.** Suma de los costos de los productos que tienen un precio vigente compatible en una tienda activa, usando el menor precio estimado por producto de RN-25 y la fórmula de RN-55. Si algún producto no tiene precio compatible, el total se muestra con la nota “sin precio: N productos”.
- **RN-15 · Archivar, no borrar.** Una compra se termina cuando el usuario elige “Terminar compra” (acción explícita; no se dispara por marcar todos los productos). Si quedan productos sin marcar, se pregunta: “Pasar los N pendientes a una lista nueva” (opción por defecto) o “Archivar así”. Al terminar, la lista se archiva y se guarda en el historial; las listas archivadas no cuentan para RN-12. Borrar pide confirmación y no se puede deshacer.

## Productos dentro de una lista

Cada producto de una lista es un producto del catálogo. En una lista no se crean productos: se eligen del catálogo (RN-29). Los productos se crean, editan y borran en el catálogo (RN-37, RN-38).

- **RN-20 · Nombre.** Entre `LARGO_MIN_NOMBRE` y `LARGO_NOMBRE_PRODUCTO` caracteres. Se compara sin mayúsculas, tildes ni espacios extra: “Plátano” y “platano ” son el mismo producto. El catálogo guarda cada producto una sola vez por nombre normalizado. El nombre se valida al crear o editar un producto en el catálogo; crear o renombrar un producto con un nombre normalizado que ya existe muestra “Ya existe el producto X”.
- **RN-21 · Cantidad.** Se guarda como entero en milésimas (`ESCALA_CANTIDAD` = 1000; 1.5 lb = 1500), igual que el dinero en centavos (RN-04): nunca como double. Rango: mayor o igual que `CANTIDAD_MIN` y hasta `MAX_CANTIDAD_MILESIMAS`. Admite hasta `MAX_DECIMALES_CANTIDAD` decimales solo en unidades de peso o volumen (`UNIDADES_PESO_VOLUMEN`); en `UNIDADES_ENTERAS` debe ser entera (1.5 unidades no). Si un producto pasa de una unidad de peso o volumen a unidad o paquete, no se redondea: se pide la cantidad de nuevo con el aviso “Escribe la cantidad en <unidad>”.
- **RN-22 · Unidad.** Una de `UNIDADES_VALIDAS`: unidad, lb, kg, litro, galón, paquete. Por defecto, la última usada con ese producto.
- **RN-23 · Categoría.** Una de `CATEGORIAS_VALIDAS` (la lista ordenada de RN-28, incluida “Otros”). Es la del producto en el catálogo. En la lista no se cambia: se cambia editando el producto en el catálogo (RN-38).
- **RN-24 · Duplicados en la misma lista.** Si el producto ya está con la misma unidad, se suma la cantidad; la fila conserva su orden (RN-28). Con otra unidad, se agrega como fila aparte con orden nuevo (último + 1).
- **RN-25 · Precio estimado desde tiendas.** La app no guarda ni solicita un precio manual por producto de la lista. Para cada producto se toma el menor precio por unidad base entre los precios vigentes de las tiendas activas que sean convertibles a la unidad de la lista (RN-34 y RN-35). Se calcula el costo para la cantidad de la lista y se redondea según RN-55. El estimado se deriva de los precios actuales del catálogo cada vez que se consulta la lista; si cambian los precios de tienda, el estimado cambia. Si no hay un precio compatible en ninguna tienda activa, el producto queda sin estimado. Si el producto no tiene precio compatible pero sí tiene precios en tiendas activas con una unidad de otra dimensión (RN-35), la lista y el comparador lo avisan: “Leche: hay precios por unidad, pero en la lista está en litros”, con un botón para cambiar la unidad del producto en la lista. Nunca se convierte entre dimensiones. El precio pagado durante la compra sigue siendo un dato aparte (RN-82).

- **RN-26 · Marcar.** Marcar o desmarcar no cambia el costo estimado ni la cantidad. Los estimados pueden cambiar cuando cambian los precios de tienda (RN-25). Los marcados bajan al final de su categoría.
- **RN-27 · Sugerencias.** “Compras frecuentes” muestra los `MAX_SUGERENCIAS` productos más agregados en los últimos `DIAS_FRECUENTES` días que no están ya en la lista.
- **RN-28 · Orden en la lista.** Los productos se agrupan por categoría, en el orden fijo de `CATEGORIAS_VALIDAS`: Frutas y verduras, Lácteos y huevos, Carnes, Granos y despensa, Limpieza, Otros. Dentro de cada categoría van primero los pendientes y después los marcados (RN-26). Dentro de cada grupo se ordenan por el campo `orden`, un entero que se asigna al agregar (último + 1) y que cambia solo si el usuario arrastra el producto. Al marcar o desmarcar, el producto conserva su `orden`, así vuelve a su lugar. Los productos importados (RN-65) entran en el orden en que vienen en el archivo; si combinan con uno existente (RN-66), conservan el orden del existente.
- **RN-29 · Agregar a una lista.** “Agregar producto” muestra un buscador del catálogo y las compras frecuentes (RN-27). Se elige un producto del catálogo y se indican cantidad (RN-21) y unidad (RN-22); la unidad por defecto es la última usada con ese producto o, si no hay, la del catálogo. Si el catálogo está vacío o la búsqueda no encuentra el producto, la app dice “Ese producto no está en el catálogo” con el botón “Crear en el catálogo”, que abre el formulario de producto nuevo del catálogo con el nombre ya escrito; al guardarlo, el producto queda elegido para la lista.

## Catálogo, tiendas y precios

El catálogo guarda cada producto una sola vez, y cada producto puede tener un precio por tienda. Los precios los anota el usuario.

**Estructura:** `Tienda` (nombre) ← `Precio` (producto, tienda, monto en centavos, cantidad y unidad de la presentación, fecha) → `Producto` (nombre, categoría, unidad por defecto).

- **RN-30 · Tiendas.** Nombre entre `LARGO_MIN_NOMBRE` y `LARGO_NOMBRE_TIENDA` caracteres, único (sin distinguir mayúsculas ni tildes). Se puede cambiar el nombre de una tienda, con la misma validación. Borrar una tienda borra sus precios vigentes y su historial de precios, con confirmación.
- **RN-31 · Un precio vigente por producto y tienda.** Anotar un precio nuevo reemplaza al anterior; el anterior pasa al historial de precios.
- **RN-32 · Monto válido.** Mayor o igual que `MONTO_MIN` y hasta `MAX_MONTO_CENTAVOS` en la moneda de la app (RN-50).
- **RN-33 · Precio viejo.** Un precio con más de `DIAS_PRECIO_VIEJO` días se marca “viejo”. Se sigue usando, pero el comparador lo señala. Cambiar `DIAS_PRECIO_VIEJO` aplica retroactivamente a todos los precios guardados.
- **RN-34 · Presentación.** Cada precio guarda su presentación: cantidad (entero en milésimas, mayor o igual que `CANTIDAD_MIN` y hasta `MAX_CANTIDAD_MILESIMAS`, con las mismas reglas de decimales que RN-21 según la unidad) y unidad (una de `UNIDADES_VALIDAS`). Para comparar se calcula el precio por unidad base: libra para peso, litro para volumen, unidad para lo demás. De kg a lb se **divide** entre `KG_POR_LB` (0.45359237, exacto); de galón a litro se multiplica por `LITROS_POR_GALON` (3.785411784, exacto). Así todo factor es un decimal finito y RN-55 se cumple sin redondeos intermedios. El precio por unidad base nunca se redondea ni se guarda: sirve solo para ordenar y se redondea únicamente al mostrarlo (RN-55).
- **RN-35 · Sin conversión posible.** Dos precios en unidades que no se pueden convertir (paquete contra lb) no se comparan entre sí.
- **RN-36 · Más barato.** El “desde” del catálogo es el precio por unidad base más bajo entre los precios cuya unidad sea de la misma dimensión que la unidad por defecto del producto (peso con peso, volumen con volumen, unidad/paquete con unidad/paquete). Los precios de otra dimensión no entran en el “desde”. En empate gana el precio más reciente.
- **RN-37 · Borrar un producto del catálogo.** Si el producto está en alguna lista activa, no se puede borrar: la app dice en qué listas está. Si solo está en listas archivadas, se puede borrar con confirmación; en el historial queda su nombre como texto. Borrarlo borra también sus precios y su historial de precios.
- **RN-38 · Editar un producto del catálogo.** Se pueden cambiar el nombre (RN-20), la categoría (RN-23) y la unidad por defecto (RN-22). El cambio de nombre y de categoría se ve en las listas activas; las listas archivadas conservan el nombre y la categoría que tenían (RN-37). Cambiar la unidad por defecto no cambia la unidad de los productos que ya están en listas.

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
- **RN-42 · Productos sin ningún precio.** Se excluyen de todos los totales y se listan como “sin precio en ninguna tienda”. Si tienen precios en otra dimensión, se muestra el aviso de unidad de RN-25.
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

## Compartir por archivo

Al compartir, la lista viaja completa dentro de un archivo JSON que el usuario envía por WhatsApp (o cualquier app, desde el menú Compartir de Android); quien lo recibe obtiene una copia, no una lista sincronizada. No hay servidor ni enlaces.

- **RN-60 · Qué se comparte.** Nombre de la lista y, por producto: nombre, cantidad (en milésimas, entero), unidad y categoría. No viajan montos, moneda, precios estimados, precios por tienda, las marcas de “en el carrito” ni ids internos.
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

## Modo compra y presupuesto

Cada lista puede tener un presupuesto; en el modo compra la app lleva la cuenta de lo que va en el carrito y avisa antes de pasarse, pero nunca impide agregar un producto.

- **RN-80 · Presupuesto.** Opcional, uno por lista, en centavos, entre `MONTO_MIN` y `MAX_MONTO_CENTAVOS`. Se puede poner o cambiar en cualquier momento, también durante la compra. Una lista sin presupuesto no muestra avisos de presupuesto.
- **RN-81 · Cuentas.** El presupuesto es el dinero que el comprador lleva; lo ingresa y cambia independientemente de los precios. “En el carrito” = suma de los costos de los productos marcados. “Falta comprar” = suma de los no marcados. “Te quedan” = presupuesto − en el carrito; si es negativo se muestra “Te pasaste por”. Cada costo usa el precio pagado (RN-82) si existe y, si no, el estimado actual de RN-25.
- **RN-82 · Precio pagado.** Al marcar un producto, el usuario puede escribir lo que realmente costó. Se guarda aparte del precio estimado, en centavos, y lo reemplaza en las cuentas de RN-81. No cambia el catálogo por sí solo (ver RN-87).
- **RN-83 · Productos sin precio.** Al marcar un producto sin precio pagado ni precio estimado compatible de tienda, se pide el precio pagado. Si el usuario lo omite, el producto no suma, y las cuentas muestran “+ N sin precio” con el aviso “El presupuesto no incluye N productos sin precio”.
- **RN-84 · Aviso antes de pasarse.** Si al marcar un producto “En el carrito” superaría el presupuesto, antes de marcarlo se muestra “Con <producto> te pasas por L X” con dos opciones: “No llevar” (queda sin marcar) y “Agregar igual” (se marca). La app avisa, nunca bloquea.
- **RN-85 · Aviso anticipado.** Si “En el carrito” + “Falta comprar”, calculado con precios pagados y estimados actuales de RN-25, supera el presupuesto, se muestra “Si compras todo te pasas por L X”. Cada producto pendiente cuyo costo sea mayor que “Te quedan” se marca “Ya no alcanza”.
- **RN-86 · Cerca del límite.** Cuando “Te quedan” es igual o menor que `PORCENTAJE_AVISO_PRESUPUESTO` del presupuesto, la cifra y la barra cambian al color de alerta.
- **RN-87 · Pantalla de modo compra.** Casillas de al menos `TAMANO_MIN_CASILLA`; la pantalla no se apaga mientras el modo compra está abierto; después de marcar o desmarcar aparece “Deshacer” durante `SEGUNDOS_DESHACER` segundos. Marcar aquí es lo mismo que marcar en la lista (RN-26).
- **RN-88 · Al terminar la compra.** Además de RN-15, se muestra un resumen: gastado contra presupuesto. Si hay precios pagados, se ofrece guardarlos en el catálogo como precio de la tienda que el usuario elija (RN-31); nunca se guardan sin preguntar. El resumen queda en el historial con su fecha.

## Versión gratis y Pro

La versión gratis permite comparar entre 2 tiendas en un solo lugar; Pro quita los límites y desbloquea el reparto entre tiendas.

| Función | Gratis | Pro |
|---|---|---|
| Listas activas | Hasta `MAX_LISTAS_GRATIS` (RN-12) | Ilimitadas |
| Tiendas activas | Hasta `MAX_TIENDAS_GRATIS` | Ilimitadas |
| Presupuesto y modo compra | Sí | Sí |
| Comparador “En un solo lugar” | Sí | Sí |
| Comparador “Repartido” | Bloqueado, muestra el ahorro (RN-73) | Sí |
| Historial y evolución de precios | No | Sí |
| Compartir por archivo | Sí | Sí |

- **RN-70 · Una sola fuente de verdad.** Todo límite de la versión gratis se consulta en el dominio con el estado Pro (RN-74); la interfaz nunca decide por su cuenta qué está bloqueado.
- **RN-71 · Tiendas en gratis.** Hasta `MAX_TIENDAS_GRATIS` tiendas activas. Al intentar crear una más se muestra “La versión gratis compara hasta 2 tiendas. Pásate a Pro para agregar más”.
- **RN-72 · Bajar de Pro a gratis.** No se borra nada.
  - Tiendas: si hay más de `MAX_TIENDAS_GRATIS`, el usuario elige cuáles quedan activas; mientras no elige, quedan las que tienen más precios (empate: alfabético). Las inactivas conservan sus precios, pero no entran en el “desde” (RN-36), en RN-25 ni en el comparador.
  - Listas: las que pasen de `MAX_LISTAS_GRATIS` se conservan y se pueden usar, pero no se crean ni importan listas nuevas hasta estar por debajo del límite.
  - Al volver a Pro, todo se reactiva tal como estaba.

- **RN-73 · “Repartido” bloqueado.** En la versión gratis el comparador igual calcula el reparto (RN-44) y, si ahorra más de `AHORRO_MINIMO_REPARTIR`, muestra solo el ahorro: “Repartiendo ahorrarías L 47.00 · Pro”. El detalle de qué comprar en cada tienda queda oculto.
- **RN-74 · Estado Pro.** Se compra con Google Play Billing. El estado se guarda en el teléfono y se verifica con Google Play cuando hay conexión; sin conexión se respeta el último estado verificado. Es la única excepción a RN-02, y ninguna función depende de que esa verificación responda.

## Valores configurables

Estos son los valores iniciales; cada uno es una constante en la capa de dominio y los marcados como ajuste se pueden cambiar desde Ajustes. Las constantes marcadas como derivadas se calculan a partir de las primarias.

| Constante | Valor inicial | Regla | ¿Ajuste del usuario? |
|---|---|---|---|
| `ESCALA_MONTO` | 100 (centavos) | RN-04 | No |
| `DECIMALES_MONTO` | Derivada: log10(`ESCALA_MONTO`) = 2 | RN-53 | No |
| `LARGO_MIN_NOMBRE` | 1 carácter | RN-10, RN-20, RN-30 | No |
| `LARGO_NOMBRE_LISTA` | 40 caracteres | RN-10 | No |
| `MAX_LISTAS_GRATIS` | 3 | RN-12, RN-72 | No |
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
| `SEGUNDOS_DESHACER` | 5 | RN-87 | No |
