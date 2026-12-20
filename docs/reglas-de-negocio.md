# Reglas de negocio · App de lista de compras

> Copia de las reglas de negocio publicadas en https://claude.ai/artifact/T4pFykv2w8ca69ipSNxLTQ (revisión del 2026-12-19). Si hay diferencias, manda el documento publicado; actualiza esta copia cuando cambie.

2026-12-19 · Edwin Torres

## Principios generales

La app funciona sin servidor ni cuenta: todos los datos viven en el teléfono y solo salen de él cuando el usuario comparte una lista. Cada regla tiene un código (RN-xx) para citarla en el código y en las pruebas.

- **RN-01 · Datos locales.** Listas, catálogo, tiendas, precios y ajustes se guardan solo en la base de datos del teléfono.
- **RN-02 · Sin conexión.** Ninguna función requiere internet. La app nunca consulta precios en línea. La única conexión es la verificación de la compra Pro (RN-74).
- **RN-03 · Reglas en el dominio.** Toda validación y todo cálculo (totales, comparaciones, conversiones, límites) vive en la capa de dominio. La interfaz solo muestra resultados.
- **RN-04 · Dinero en enteros.** Los montos se guardan en centavos (entero), nunca en decimales de punto flotante. L 98.50 se guarda como 9850. La escala es `ESCALA_MONTO` = 100. Solo se aceptan monedas de 2 decimales (`MONEDAS_ISO_VALIDAS`), de modo que todas comparten la misma escala.
- **RN-05 · Valores configurables.** Todo límite, umbral o factor de conversión es una constante con nombre, y todas están en la tabla de la sección «Valores configurables». Una constante que no esté en esa tabla no debe existir en el código. Las constantes derivadas se calculan a partir de las primarias, no se escriben a mano.

## Listas

Una lista es un conjunto de productos por comprar, con nombre propio. Todos los montos se muestran en la moneda de la app (RN-50).

- **RN-10 · Nombre obligatorio.** Entre `LARGO_MIN_NOMBRE` y `LARGO_NOMBRE_LISTA` caracteres, sin espacios al inicio ni al final.
- **RN-11 · Nombres repetidos.** Se permiten, pero al importar una lista con un nombre que ya existe se agrega un sufijo: “Súper de la semana (2)”. El sufijo solo aplica cuando se crea una lista nueva; al combinar con una existente (RN-65) no se usa.
- **RN-12 · Límite de listas.** Versión gratis: hasta `MAX_LISTAS_GRATIS` listas activas. Pro: sin límite. Al importar un enlace (RN-65), si ya se está en el límite y el usuario elige “agregar como lista nueva”, se rechaza con el aviso “Alcanzaste el límite de listas. Combina con una existente o elimina una”. Una lista partida (RN-62) cuenta como una sola lista activa: la primera parte crea la lista y las siguientes se agregan a ella. En el límite, una parte cuyo grupo ya existe solo se puede combinar: la opción de importarla como lista nueva no se ofrece.
- **RN-13 · Progreso.** Progreso = productos marcados ÷ productos totales. Una lista vacía muestra 0 % y no se puede compartir (RN-63).
- **RN-14 · Total estimado.** Suma de los costos de los productos que tienen precio, cada uno calculado con la fórmula de RN-55 tomando como presentación 1 unidad de la lista (costo = precio estimado × cantidad). Si algún producto no tiene precio, el total se muestra con la nota “sin precio: N productos”.
- **RN-15 · Archivar, no borrar.** Una compra se termina cuando el usuario elige “Terminar compra” (acción explícita; no se dispara por marcar todos los productos). Si quedan productos sin marcar, se pregunta: “Pasar los N pendientes a una lista nueva” (opción por defecto) o “Archivar así”. Al terminar, la lista se archiva y se guarda en el historial; las listas archivadas no cuentan para RN-12. Borrar pide confirmación y no se puede deshacer.

## Productos dentro de una lista

Cada producto de una lista apunta a un producto del catálogo; si no existe, se crea en el catálogo al agregarlo.

- **RN-20 · Nombre.** Entre `LARGO_MIN_NOMBRE` y `LARGO_NOMBRE_PRODUCTO` caracteres. Se compara sin mayúsculas, tildes ni espacios extra: “Plátano” y “platano ” son el mismo producto. El catálogo guarda cada producto una sola vez por nombre normalizado: agregar un producto con un nombre normalizado que ya existe reutiliza el del catálogo.
- **RN-21 · Cantidad.** Se guarda como entero en milésimas (`ESCALA_CANTIDAD` = 1000; 1.5 lb = 1500), igual que el dinero en centavos (RN-04): nunca como double. Rango: mayor o igual que `CANTIDAD_MIN` y hasta `MAX_CANTIDAD_MILESIMAS`. Admite hasta `MAX_DECIMALES_CANTIDAD` decimales solo en unidades de peso o volumen (`UNIDADES_PESO_VOLUMEN`); en `UNIDADES_ENTERAS` debe ser entera (1.5 unidades no). Si un producto pasa de una unidad de peso o volumen a unidad o paquete, no se redondea: se pide la cantidad de nuevo con el aviso “Escribe la cantidad en <unidad>”.
- **RN-22 · Unidad.** Una de `UNIDADES_VALIDAS`: unidad, lb, kg, litro, galón, paquete. Por defecto, la última usada con ese producto.
- **RN-23 · Categoría.** Una de `CATEGORIAS_VALIDAS` (la lista ordenada de RN-28, incluida “Otros”). Por defecto, la del producto en el catálogo.
- **RN-24 · Duplicados en la misma lista.** Si el producto ya está con la misma unidad, se suma la cantidad; la fila conserva su orden (RN-28). Con otra unidad, se agrega como fila aparte con orden nuevo (último + 1).
- **RN-25 · Precio estimado.** Opcional. Es el precio de 1 unidad de la lista, en centavos. Cada producto guarda el origen del precio: `manual` o `catalogo`.
  - Si el usuario no lo escribe, se toma el precio por unidad base más bajo entre los precios del catálogo cuya unidad sea de la misma dimensión que la unidad de la lista (no el “desde” de RN-36, que usa la unidad por defecto). Se lleva a 1 unidad de la lista con la fórmula de RN-55. Si no hay precios de esa dimensión, queda sin precio.
  - El valor se calcula una sola vez, al agregar el producto, y se guarda redondeado al centavo (mitad hacia arriba), con origen `catalogo`. No cambia solo si después cambian los precios del catálogo.
  - La lista ofrece “Actualizar precios desde el catálogo”, que vuelve a calcular solo los precios con origen `catalogo`. Los escritos a mano no se tocan.

- **RN-26 · Marcar.** Marcar o desmarcar no cambia precio ni cantidad. Los marcados bajan al final de su categoría.
- **RN-27 · Sugerencias.** “Compras frecuentes” muestra los `MAX_SUGERENCIAS` productos más agregados en los últimos `DIAS_FRECUENTES` días que no están ya en la lista.
- **RN-28 · Orden en la lista.** Los productos se agrupan por categoría, en el orden fijo de `CATEGORIAS_VALIDAS`: Frutas y verduras, Lácteos y huevos, Carnes, Granos y despensa, Limpieza, Otros. Dentro de cada categoría van primero los pendientes y después los marcados (RN-26). Dentro de cada grupo se ordenan por el campo `orden`, un entero que se asigna al agregar (último + 1) y que cambia solo si el usuario arrastra el producto. Al marcar o desmarcar, el producto conserva su `orden`, así vuelve a su lugar. Los productos importados (RN-65) entran en el orden en que vienen en el enlace; si combinan con uno existente (RN-66), conservan el orden del existente.

## Catálogo, tiendas y precios

El catálogo guarda cada producto una sola vez, y cada producto puede tener un precio por tienda. Los precios los anota el usuario.

**Estructura:** `Tienda` (nombre) ← `Precio` (producto, tienda, monto en centavos, cantidad y unidad de la presentación, fecha) → `Producto` (nombre, categoría, unidad por defecto).

- **RN-30 · Tiendas.** Nombre entre `LARGO_MIN_NOMBRE` y `LARGO_NOMBRE_TIENDA` caracteres, único (sin distinguir mayúsculas ni tildes). Borrar una tienda borra sus precios vigentes y su historial de precios, con confirmación.
- **RN-31 · Un precio vigente por producto y tienda.** Anotar un precio nuevo reemplaza al anterior; el anterior pasa al historial de precios.
- **RN-32 · Monto válido.** Mayor o igual que `MONTO_MIN` y hasta `MAX_MONTO_CENTAVOS` en la moneda de la app (RN-50).
- **RN-33 · Precio viejo.** Un precio con más de `DIAS_PRECIO_VIEJO` días se marca “viejo”. Se sigue usando, pero el comparador lo señala. Cambiar `DIAS_PRECIO_VIEJO` aplica retroactivamente a todos los precios guardados.
- **RN-34 · Presentación.** Cada precio guarda su presentación: cantidad (entero en milésimas, mayor o igual que `CANTIDAD_MIN` y hasta `MAX_CANTIDAD_MILESIMAS`, con las mismas reglas de decimales que RN-21 según la unidad) y unidad (una de `UNIDADES_VALIDAS`). Para comparar se calcula el precio por unidad base: libra para peso, litro para volumen, unidad para lo demás. De kg a lb se **divide** entre `KG_POR_LB` (0.45359237, exacto); de galón a litro se multiplica por `LITROS_POR_GALON` (3.785411784, exacto). Así todo factor es un decimal finito y RN-55 se cumple sin redondeos intermedios. El precio por unidad base nunca se redondea ni se guarda: sirve solo para ordenar y se redondea únicamente al mostrarlo (RN-55).
- **RN-35 · Sin conversión posible.** Dos precios en unidades que no se pueden convertir (paquete contra lb) no se comparan entre sí.
- **RN-36 · Más barato.** El “desde” del catálogo es el precio por unidad base más bajo entre los precios cuya unidad sea de la misma dimensión que la unidad por defecto del producto (peso con peso, volumen con volumen, unidad/paquete con unidad/paquete). Los precios de otra dimensión no entran en el “desde”. En empate gana el precio más reciente.
- **RN-37 · Borrar un producto del catálogo.** Si el producto está en alguna lista activa, no se puede borrar: la app dice en qué listas está. Si solo está en listas archivadas, se puede borrar con confirmación; en el historial queda su nombre como texto. Borrarlo borra también sus precios y su historial de precios.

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

La app usa una sola moneda, que elige el usuario, y solo sirve para mostrar el símbolo: no hay tasas de cambio ni conversiones.

- **RN-50 · Moneda de la app.** Una sola para toda la app, `MONEDA_DEFECTO` (HNL) por defecto. El usuario la elige en Ajustes entre `MONEDAS_ISO_VALIDAS`. Todos los montos (precios, totales, presupuesto, ahorro) se muestran con el formato de RN-53.
- **RN-51 · Sin moneda por precio.** Los montos se guardan solo como centavos; no guardan moneda propia. Todos los precios del catálogo y de las listas se entienden en la moneda de la app.
- **RN-52 · Cambiar la moneda.** Solo cambia el símbolo: ningún monto se convierte ni se modifica. Antes de cambiarla se avisa “Los precios guardados no se convierten; solo cambia el símbolo” y se pide confirmar.
- **RN-53 · Formato de montos.** Todo monto que se muestra lleva el símbolo de la moneda (`SIMBOLO_POR_MONEDA`), un espacio, coma como separador de miles y siempre `DECIMALES_MONTO` decimales con punto: “L 1,250.00”, “L 98.00”, “US$ 3.80”. Esto aplica a precios, totales, presupuesto, ahorro, avisos y resúmenes. Un monto negativo se muestra sin signo, con palabras que dicen el sentido (“Te pasaste por L 150.00”). Al escribir un monto, el campo acepta hasta 2 decimales y al salir del campo lo muestra con 2 (“110” → “110.00”).
- **RN-55 · Cálculo.** El costo de cada producto se calcula en un solo paso: precio × (cantidad de la lista ÷ cantidad de la presentación, ambas en la misma unidad base). Todo el cálculo usa aritmética decimal exacta (nunca double) y se redondea una sola vez, al final, al centavo y mitad hacia arriba. Ningún valor redondeado para mostrar (por ejemplo el precio por unidad) vuelve a entrar en un cálculo. Los totales suman los costos ya redondeados de cada producto, para que coincidan con lo que se ve en pantalla.

## Compartir por enlace sin servidor

Al compartir, la lista viaja completa dentro de un enlace; quien lo recibe obtiene una copia, no una lista sincronizada.

- **RN-60 · Qué se comparte.** Nombre de la lista y, por producto: nombre, cantidad (en milésimas, entero), unidad, categoría y, solo si lo tiene, precio estimado en centavos (entero). La lista lleva además el código de la moneda de quien la comparte (RN-50). Un producto sin precio se serializa sin el campo de precio: nunca con 0 ni con null. No viajan las marcas de “en el carrito”, ni ids internos, ni el origen del precio (RN-25).
- **RN-61 · Formato.** JSON con un campo de versión (`v`: `VERSION_ENLACE`), comprimido con zlib y codificado en base64url, después del `#` del enlace: `https://<tu dominio>/lista#<datos>`. Lo que va tras el `#` no llega al hosting.
- **RN-62 · Partes.** Hasta `MAX_PRODUCTOS_ENLACE` productos en total (sumando todas las partes) y `MAX_LARGO_ENLACE` caracteres de enlace por parte (medidos sobre el string base64url final, después del `#`). Si se pasa del largo, la lista se divide en partes, con un máximo de `MAX_PARTES_ENLACE`.
  - Cada parte lleva el mismo identificador de grupo (`LARGO_ID_GRUPO` caracteres al azar del alfabeto `ALFABETO_ID_GRUPO`), su número y el total de partes, y se muestra con el sufijo “(1/2)”, “(2/2)”.
  - Cada parte se puede importar sola. El identificador de grupo y los números de parte recibidos se guardan como campos ocultos de la lista.
  - Si llega una parte cuyo grupo ya existe en una lista del teléfono, se ofrece agregarla a esa lista (RN-66). Si el usuario rechaza, la parte se importa como lista nueva con el sufijo de RN-11 y el grupo se conserva; en el límite de RN-12 no se ofrece rechazar. Si ya hay más de una lista con el mismo grupo, la siguiente parte se ofrece a la más antigua.
  - El sufijo “(1/2)” se quita cuando están todas las partes; el sufijo de RN-11 (“(2)”) solo se quita si el usuario renombra la lista. Mientras falten partes, la lista muestra “Faltan partes: 1 de 2 recibida”. Una parte con un número ya recibido se ignora.

- **RN-63 · Qué listas se pueden compartir.** Una lista vacía no se puede compartir (RN-13). Una lista con más de `MAX_PRODUCTOS_ENLACE` productos tampoco se comparte completa: la app avisa “Esta lista tiene N productos; se pueden compartir hasta 60” y, si los pendientes caben, ofrece compartir solo los pendientes. Nunca recorta la lista sin avisar.
- **RN-64 · Validar al recibir.** Se rechaza el enlace si:
  Que un producto no traiga precio no es error. Mensaje: “Este enlace está incompleto o dañado”. La app nunca se cierra por un enlace inválido.
  - no se puede descomprimir o la versión no se conoce;
  - el total de partes supera `MAX_PARTES_ENLACE`, el número de parte es menor que 1 o mayor que el total, o el total no coincide con el de otras partes del mismo grupo ya recibidas;
  - la suma de productos del grupo supera `MAX_PRODUCTOS_ENLACE`;
  - el nombre de la lista rompe RN-10, o algún producto rompe RN-20, RN-21, RN-22 o RN-23;
  - un producto trae precio y ese precio rompe RN-32, RN-34, o la lista llega sin código de moneda o con uno fuera de `MONEDAS_ISO_VALIDAS`.

- **RN-65 · Confirmar antes de importar.** Se muestra el nombre y el número de productos, y el usuario elige: agregar como lista nueva o combinar con una existente. Si ya se está en el límite de listas (RN-12), “agregar como lista nueva” se rechaza con el aviso de RN-12.
- **RN-66 · Al combinar.** Se aplica RN-24: mismo producto y unidad suma cantidades; si no, fila aparte. Los productos combinados conservan el orden del existente (RN-28).
- **RN-67 · Precios recibidos.** Entran como precio estimado de la lista con origen `manual` (RN-25), no como precio de tienda en el catálogo. Si la moneda del enlace no es la moneda de la app, los productos se importan sin precio y se avisa “Los precios venían en USD y no se importaron”, porque no hay conversiones (RN-52).

## Modo compra y presupuesto

Cada lista puede tener un presupuesto; en el modo compra la app lleva la cuenta de lo que va en el carrito y avisa antes de pasarse, pero nunca impide agregar un producto.

- **RN-80 · Presupuesto.** Opcional, uno por lista, en centavos, entre `MONTO_MIN` y `MAX_MONTO_CENTAVOS`. Se puede poner o cambiar en cualquier momento, también durante la compra. Una lista sin presupuesto no muestra avisos de presupuesto.
- **RN-81 · Cuentas.** “En el carrito” = suma de los costos de los productos marcados. “Falta comprar” = suma de los no marcados. “Te quedan” = presupuesto − en el carrito; si es negativo se muestra “Te pasaste por”. Cada costo se calcula como en RN-14, con el precio pagado (RN-82) si existe y si no con el precio estimado.
- **RN-82 · Precio pagado.** Al marcar un producto, el usuario puede escribir lo que realmente costó. Se guarda aparte del precio estimado, en centavos, y lo reemplaza en las cuentas de RN-81. No cambia el catálogo por sí solo (ver RN-87).
- **RN-83 · Productos sin precio.** Al marcar un producto sin precio estimado, se pide el precio pagado. Si el usuario lo omite, el producto no suma, y las cuentas muestran “+ N sin precio” con el aviso “El presupuesto no incluye N productos sin precio”.
- **RN-84 · Aviso antes de pasarse.** Si al marcar un producto “En el carrito” superaría el presupuesto, antes de marcarlo se muestra “Con <producto> te pasas por L X” con dos opciones: “No llevar” (queda sin marcar) y “Agregar igual” (se marca). La app avisa, nunca bloquea.
- **RN-85 · Aviso anticipado.** Si “En el carrito” + “Falta comprar” supera el presupuesto, se muestra “Si compras todo te pasas por L X”. Cada producto pendiente cuyo costo sea mayor que “Te quedan” se marca “Ya no alcanza”.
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
| Compartir por enlace | Sí | Sí |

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
| `MONEDA_DEFECTO` | HNL | RN-50 | Sí |
| `MONEDAS_ISO_VALIDAS` | HNL, USD, GTQ, NIO, CRC (códigos ISO 4217 de 2 decimales) | RN-04, RN-50, RN-64 | No |
| `SIMBOLO_POR_MONEDA` | HNL: L · USD: US$ · GTQ: Q · NIO: C$ · CRC: ₡ | RN-53 | No |
| `VERSION_ENLACE` | 1 | RN-61 | No |
| `MAX_PRODUCTOS_ENLACE` | 60 (total, sumando partes) | RN-62, RN-63, RN-64 | No |
| `MAX_LARGO_ENLACE` | 2000 caracteres (base64url final, por parte) | RN-62 | No |
| `LARGO_ID_GRUPO` | 8 caracteres | RN-62 | No |
| `ALFABETO_ID_GRUPO` | base64url (A-Z, a-z, 0-9, -, _) | RN-62 | No |
| `MAX_PARTES_ENLACE` | 10 | RN-62, RN-64 | No |
| `MAX_TIENDAS_GRATIS` | 2 | RN-71, RN-72 | No |
| `PORCENTAJE_AVISO_PRESUPUESTO` | 10 % | RN-86 | No |
| `TAMANO_MIN_CASILLA` | 48 px | RN-87 | No |
| `SEGUNDOS_DESHACER` | 5 | RN-87 | No |
