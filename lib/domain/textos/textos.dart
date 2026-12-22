import '../constantes/valores_configurables.dart';
import '../reglas/guia.dart';
import '../valores/categoria.dart';
import '../valores/idioma.dart';
import '../valores/unidad.dart';

/// RN-56: los mensajes que arman las reglas, en español e inglés. Cada texto
/// lleva sus dos versiones juntas para revisarlas lado a lado.
///
/// [actual] lo fija la app al elegir el idioma; las reglas lo leen al armar
/// cada mensaje. Por defecto, español.
final class Textos {
  const Textos(this.idioma);

  final Idioma idioma;

  static Textos actual = const Textos(Idioma.espanol);

  bool get _en => idioma == Idioma.ingles;
  String _t(String es, String en) => _en ? en : es;

  static const _maxListas = ValoresConfigurables.maxListasGratis;
  static const _maxProductos = ValoresConfigurables.maxProductosGratis;
  static const _maxTiendas = ValoresConfigurables.maxTiendasGratis;

  // ───────────────────────── Valores ─────────────────────────

  String unidad(Unidad u) => _en
      ? switch (u) {
          Unidad.unidad => 'unit',
          Unidad.lb => 'lb',
          Unidad.kg => 'kg',
          Unidad.litro => 'liter',
          Unidad.galon => 'gallon',
          Unidad.paquete => 'pack',
        }
      : switch (u) {
          Unidad.unidad => 'unidad',
          Unidad.lb => 'lb',
          Unidad.kg => 'kg',
          Unidad.litro => 'litro',
          Unidad.galon => 'galón',
          Unidad.paquete => 'paquete',
        };

  String unidadPlural(Unidad u) => _en
      ? switch (u) {
          Unidad.unidad => 'units',
          Unidad.lb => 'lb',
          Unidad.kg => 'kg',
          Unidad.litro => 'liters',
          Unidad.galon => 'gallons',
          Unidad.paquete => 'packs',
        }
      : switch (u) {
          Unidad.unidad => 'unidades',
          Unidad.lb => 'lb',
          Unidad.kg => 'kg',
          Unidad.litro => 'litros',
          Unidad.galon => 'galones',
          Unidad.paquete => 'paquetes',
        };

  String categoria(Categoria c) => _en
      ? switch (c) {
          Categoria.frutasYVerduras => 'Fruits and vegetables',
          Categoria.lacteosYHuevos => 'Dairy and eggs',
          Categoria.carnes => 'Meat',
          Categoria.granosYDespensa => 'Grains and pantry',
          Categoria.limpieza => 'Cleaning',
          Categoria.otros => 'Other',
        }
      : switch (c) {
          Categoria.frutasYVerduras => 'Frutas y verduras',
          Categoria.lacteosYHuevos => 'Lácteos y huevos',
          Categoria.carnes => 'Carnes',
          Categoria.granosYDespensa => 'Granos y despensa',
          Categoria.limpieza => 'Limpieza',
          Categoria.otros => 'Otros',
        };

  String cantidadInvalida({required bool conDecimales}) => conDecimales
      ? _t(
          'Escribe una cantidad válida, con hasta '
              '${ValoresConfigurables.maxDecimalesCantidad} decimales',
          'Enter a valid quantity, with up to '
              '${ValoresConfigurables.maxDecimalesCantidad} decimals',
        )
      : _t('Escribe una cantidad válida', 'Enter a valid quantity');

  String cantidadEntera(Unidad u) => _t(
    'En ${unidad(u)} la cantidad debe ser entera',
    'In ${unidad(u)} the quantity must be a whole number',
  );

  String cantidadRango(String minimo, String maximo) => _t(
    'La cantidad debe estar entre $minimo y $maximo',
    'The quantity must be between $minimo and $maximo',
  );

  String cantidadEn(Unidad u) => _t(
    'Escribe la cantidad en ${unidad(u)}',
    'Enter the quantity in ${unidad(u)}',
  );

  String get cantidadPasaMaximo => _t(
    'Con esta cantidad el producto pasaría de 999',
    'With this quantity the product would go over 999',
  );

  String get montoInvalido => _t(
    'Escribe un monto válido, con hasta '
        '${ValoresConfigurables.decimalesMonto} decimales',
    'Enter a valid amount, with up to '
        '${ValoresConfigurables.decimalesMonto} decimals',
  );

  String montoRango(String minimo, String maximo) => _t(
    'El monto debe estar entre $minimo y $maximo',
    'The amount must be between $minimo and $maximo',
  );

  String get simboloInvalido => _t(
    'Escribe un símbolo de 1 a ${ValoresConfigurables.largoMaxSimbolo} '
        'caracteres, sin espacios ni números',
    'Enter a symbol of 1 to ${ValoresConfigurables.largoMaxSimbolo} '
        'characters, without spaces or numbers',
  );

  String get nombreListaVacio =>
      _t('Escribe un nombre para la lista', 'Enter a name for the list');
  String get nombreProductoVacio =>
      _t('Escribe el nombre del producto', 'Enter the product name');
  String get nombreTiendaVacio =>
      _t('Escribe el nombre de la tienda', 'Enter the store name');
  String nombreLargo(int maximo) => _t(
    'El nombre puede tener hasta $maximo caracteres',
    'The name can have up to $maximo characters',
  );

  /// RN-10: "Compra del 20 dic" / "Shopping Dec 20".
  String nombreListaPorDefecto(DateTime fecha) => _en
      ? 'Shopping ${_mesesEn[fecha.month - 1]} ${fecha.day}'
      : 'Compra del ${fecha.day} ${_mesesEs[fecha.month - 1]}';

  /// RN-92: mes abreviado ("dic" / "Dec").
  String mesCorto(int mes) => (_en ? _mesesEn : _mesesEs)[mes - 1];

  static const _mesesEs = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  static const _mesesEn = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  // ───────────────────────── Ajustes ─────────────────────────

  String get diasInvalidos => _t(
    'Escribe una cantidad de días mayor que cero',
    'Enter a number of days greater than zero',
  );

  String get tiendasRepartirInvalidas => _t(
    'Elige entre ${ValoresConfigurables.minTiendasRepartir} y '
        '${ValoresConfigurables.maxTiendasRepartirPermitido} tiendas',
    'Choose between ${ValoresConfigurables.minTiendasRepartir} and '
        '${ValoresConfigurables.maxTiendasRepartirPermitido} stores',
  );

  // ───────────────────────── Catálogo ─────────────────────────

  String get limiteTiendas => _t(
    'La versión gratis compara hasta $_maxTiendas tiendas. '
        'Pásate a Pro para agregar más',
    'The free version compares up to $_maxTiendas stores. '
        'Go Pro to add more',
  );

  String get limiteProductos => _t(
    'La versión gratis permite $_maxProductos productos en el catálogo',
    'The free version allows $_maxProductos products in the catalog',
  );

  String productoYaExiste(String nombre) =>
      _t('Ya existe el producto $nombre', 'The product $nombre already exists');

  String get productoYaNoEsta => _t(
    'Este producto ya no está en el catálogo',
    'This product is no longer in the catalog',
  );

  String get tiendaYaExiste => _t(
    'Ya existe una tienda con ese nombre',
    'There is already a store with that name',
  );

  String productoEnListas(List<String> listas) => _en
      ? "Can't delete it: it's in the "
            '${listas.length == 1 ? 'list' : 'lists'} ${listas.join(', ')}'
      : 'No se puede borrar: está en '
            '${listas.length == 1 ? 'la lista' : 'las listas'} '
            '${listas.join(', ')}';

  String get elegirTiendas => _t(
    'La versión gratis compara hasta $_maxTiendas tiendas. '
        'Desactiva otra primero',
    'The free version compares up to $_maxTiendas stores. '
        'Turn another one off first',
  );

  // ───────────────────────── Listas ─────────────────────────

  String get limiteListas => _t(
    'La versión gratis permite $_maxListas listas activas. '
        'Termina o elimina una para crear otra',
    'The free version allows $_maxListas active lists. '
        'Finish or delete one to create another',
  );

  String get limiteImportar => _t(
    'Alcanzaste el límite de listas. Combina con una existente o elimina una',
    'You reached the list limit. Combine with an existing list or delete one',
  );

  String get tituloPanelPro => _t(
    'El resumen completo es de la versión Pro',
    'The full summary is a Pro feature',
  );

  String get repetirPro => _t(
    'Repetir compras es de la versión Pro',
    'Repeating purchases is a Pro feature',
  );

  String get limiteProductosImportar => _t(
    'La lista trae productos que no caben: la versión gratis permite '
        '$_maxProductos productos en el catálogo',
    "The list has products that don't fit: the free version allows "
        '$_maxProductos products in the catalog',
  );

  String get limitePendientes => _t(
    'La versión gratis permite $_maxListas listas activas. '
        'Elige "Terminar sin ellos" o elimina una lista',
    'The free version allows $_maxListas active lists. '
        'Choose "Finish without them" or delete a list',
  );

  String get compraNoTerminada =>
      _t('Esta compra no está terminada', 'This purchase is not finished');

  String productosNuevos(int n) => _en
      ? (n == 1
            ? 'Added 1 new product to your catalog. Give it a price to '
                  'compare it'
            : 'Added $n new products to your catalog. Give them a price to '
                  'compare them')
      : (n == 1
            ? 'Se agregó 1 producto nuevo a tu catálogo. Ponle precio para '
                  'compararlo'
            : 'Se agregaron $n productos nuevos a tu catálogo. Ponles precio '
                  'para compararlos');

  String seVendePor(String producto, Unidad u) => _t(
    '$producto se vende por ${unidad(u)}',
    '$producto is sold by the ${unidad(u)}',
  );

  String get noEnCatalogo => _t(
    'Ese producto no está en el catálogo',
    "That product isn't in the catalog",
  );

  String get productoYaNoEstaEnLista =>
      _t('Este producto ya no está', 'This product is no longer here');

  String get listaInactiva =>
      _t('Esta lista ya no está activa', 'This list is no longer active');

  // ───────────────────────── Compartir ─────────────────────────

  String get archivoInvalido => _t(
    'Este archivo no es una lista válida',
    'This file is not a valid list',
  );

  String get listaVaciaNoSeComparte => _t(
    'Una lista vacía no se puede compartir',
    "An empty list can't be shared",
  );

  String get textoAcompanaArchivo => _t(
    'Abre este archivo con la app Lista de compras',
    'Open this file with the Shopping List app',
  );

  String demasiadosProductosArchivo(int productos) => _t(
    'Esta lista tiene $productos productos; se pueden compartir hasta '
        '${ValoresConfigurables.maxProductosArchivo}',
    'This list has $productos products; you can share up to '
        '${ValoresConfigurables.maxProductosArchivo}',
  );

  String get nombreArchivoPorDefecto => _t('Lista', 'List');

  // ───────────────────────── Cuentas ─────────────────────────

  String presupuestoSinPrecio(int n) => _en
      ? 'The budget excludes $n ${n == 1 ? 'product' : 'products'} '
            'without a price'
      : 'El presupuesto no incluye $n '
            '${n == 1 ? 'producto' : 'productos'} sin precio';

  String sinPrecio(int n) => _en
      ? 'no price: $n ${n == 1 ? 'product' : 'products'}'
      : 'sin precio: $n ${n == 1 ? 'producto' : 'productos'}';

  // ───────────────────────── Pro ─────────────────────────
  String get playNoDisponible => _t(
    'Google Play no está disponible. Puedes seguir usando la app.',
    "Google Play isn't available. You can keep using the app.",
  );
  String get proNoDisponible => _t(
    'El producto Pro aún no está disponible en Google Play.',
    "The Pro product isn't available on Google Play yet.",
  );
  String get noSeInicioCompra =>
      _t('No se pudo iniciar la compra.', "Couldn't start the purchase.");
  String get noSeConsultoPlay => _t(
    'No se pudo consultar Google Play. Intenta más tarde.',
    "Couldn't reach Google Play. Try again later.",
  );
  String get noSeCompletoCompra =>
      _t('No se pudo completar la compra.', "Couldn't complete the purchase.");

  String get resumenGratis => _t(
    '$_maxListas listas, $_maxProductos productos, $_maxTiendas tiendas y '
        'comparador en un solo lugar.',
    '$_maxListas lists, $_maxProductos products, $_maxTiendas stores and '
        'single-store comparison.',
  );

  String get tituloListas => _t(
    'La versión gratis permite $_maxListas listas activas',
    'The free version allows $_maxListas active lists',
  );

  String get tituloProductos => _t(
    'La versión gratis permite $_maxProductos productos en el catálogo',
    'The free version allows $_maxProductos products in the catalog',
  );

  String get tituloTiendas => _t(
    'La versión gratis compara hasta $_maxTiendas tiendas',
    'The free version compares up to $_maxTiendas stores',
  );

  String get tituloCompartir => _t(
    'Compartir listas es de la versión Pro',
    'Sharing lists is a Pro feature',
  );

  String get tituloRepartir => _t(
    'Repartir la compra entre tiendas es de la versión Pro',
    'Splitting the purchase between stores is a Pro feature',
  );

  String get resumenPro => _t(
    'Listas, productos y tiendas sin límite. Repetir y compartir listas, '
        'y repartir la compra entre tiendas.',
    'Unlimited lists, products and stores. Repeat and share lists, '
        'and split the purchase between stores.',
  );

  // ───────────────────────── Guía (RN-17) ─────────────────────────

  String pasoGuia(ObjetivoGuia objetivo) => switch (objetivo) {
    ObjetivoGuia.pestanaCatalogo => _t(
      'Toca Catálogo: ahí van tus tiendas, productos y precios.',
      'Tap Catalog: your stores, products and prices go there.',
    ),
    ObjetivoGuia.botonTiendas => _t(
      'Aquí están tus tiendas. Tócalo.',
      'Your stores are here. Tap it.',
    ),
    ObjetivoGuia.nuevaTienda => _t('Toca +.', 'Tap +.'),
    ObjetivoGuia.hojaTienda => _t(
      'Escribe el nombre de la tienda y toca ✓.',
      'Type the store name and tap ✓.',
    ),
    ObjetivoGuia.masCatalogo => _t(
      'Toca + para crear un producto.',
      'Tap + to create a product.',
    ),
    ObjetivoGuia.hojaProducto => _t(
      'Escribe el nombre y cómo se vende (1 lb, 1 litro...). Toca ✓.',
      'Type the name and how it is sold (1 lb, 1 liter...). Tap ✓.',
    ),
    ObjetivoGuia.productoCatalogo => _t(
      'Toca el producto para ver sus precios.',
      'Tap the product to see its prices.',
    ),
    ObjetivoGuia.masPrecio => _t(
      'Toca + para poner el precio en una tienda.',
      'Tap + to add the price at a store.',
    ),
    ObjetivoGuia.hojaPrecio => _t(
      'Escribe el precio y toca ✓.',
      'Type the price and tap ✓.',
    ),
    ObjetivoGuia.volverPrecios => _t(
      'Toca ← para volver.',
      'Tap ← to go back.',
    ),
    ObjetivoGuia.pestanaListas => _t('Ahora toca Listas.', 'Now tap Lists.'),
    ObjetivoGuia.masListas => _t(
      'Toca + para crear tu lista.',
      'Tap + to create your list.',
    ),
    ObjetivoGuia.menuNuevaLista => _t('Toca "Nueva lista".', 'Tap "New list".'),
    ObjetivoGuia.masLista => _t(
      'Toca + para agregar productos del catálogo.',
      'Tap + to add products from the catalog.',
    ),
    ObjetivoGuia.productoBuscador => _t(
      'Toca un producto para agregarlo. Con − y + cambias la cantidad.',
      'Tap a product to add it. Use − and + to change the quantity.',
    ),
    ObjetivoGuia.botonListo => _t(
      'Toca ✓ cuando termines de agregar.',
      'Tap ✓ when you finish adding.',
    ),
    ObjetivoGuia.filaLista => _t(
      'En la tienda, toca un producto para tacharlo.',
      'At the store, tap a product to cross it off.',
    ),
    ObjetivoGuia.resumenLista => _t(
      'Aquí ves cuánto vas a gastar.',
      "Here you see how much you'll spend.",
    ),
    ObjetivoGuia.presupuesto => _t(
      'Anota cuánto dinero llevas y te avisa antes de pasarte.',
      "Enter how much money you have and it warns you before you go over.",
    ),
    ObjetivoGuia.dondeComprar => _t(
      'Con tus precios, aquí ves en qué tienda sale más barato. Tócalo.',
      'With your prices, here you see which store is cheapest. Tap it.',
    ),
  };
}
