import 'package:flutter/widgets.dart';

/// RN-56: los textos de las pantallas en español e inglés, uno junto al
/// otro. El idioma sale del `Locale` de la app (`context.t`).
extension TextosContexto on BuildContext {
  TextosApp get t =>
      TextosApp(Localizations.maybeLocaleOf(this)?.languageCode == 'en');
}

final class TextosApp {
  const TextosApp(this.en);

  final bool en;

  String _t(String es, String en_) => en ? en_ : es;

  // ─────────────────────────── Comunes ───────────────────────────
  String get cancelar => _t('Cancelar', 'Cancel');
  String get guardar => _t('Guardar', 'Save');
  String get crear => _t('Crear', 'Create');
  String get cerrar => _t('Cerrar', 'Close');
  String get borrar => _t('Borrar', 'Delete');
  String get cambiar => _t('Cambiar', 'Change');
  String get quitar => _t('Quitar', 'Remove');
  String get eliminar => _t('Eliminar', 'Delete');
  String get todos => _t('Todos', 'All');
  String get nombre => _t('Nombre', 'Name');
  String get categoria => _t('Categoría', 'Category');
  String get unidad => _t('Unidad', 'Unit');
  String get presentacion => _t('Presentación', 'Package size');
  String get tienda => _t('Tienda', 'Store');
  String get precio => _t('Precio', 'Price');
  String get presupuesto => _t('Presupuesto', 'Budget');
  String get menos => _t('Menos', 'Less');
  String get mas => _t('Más', 'More');
  String menosDe(String nombre) => _t('Menos $nombre', 'Less $nombre');
  String masDe(String nombre) => _t('Más $nombre', 'More $nombre');
  String get sinPrecio => _t('sin precio', 'no price');
  String get sinPrecioMayuscula => _t('Sin precio', 'No price');
  String nSinPrecio(int n) => _t('$n sin precio', '$n without price');
  String comprados(int marcados, int total) =>
      _t('$marcados de $total comprados', '$marcados of $total bought');
  String get cambiarNombre => _t('Cambiar nombre', 'Rename');
  String get productoCreado => _t('Producto creado', 'Product created');
  String get verGuia => _t('Ayuda', 'Help');

  // RN-17: hoja del "?".
  String get ayuda => _t('Ayuda', 'Help');
  String get quePuedoHacer => _t('¿Qué puedo hacer?', 'What can I do?');
  String get ayudaGuiada => _t('Ayuda guiada', 'Guided help');
  String get compraSinPasarte => _t('Compra sin pasarte', 'Shop within budget');
  String get pasoCrea => _t('Crea tu lista', 'Create your list');
  String get pasoCreaResto => _t('de compras.', 'of things to buy.');
  String get pasoAgrega => _t('Agrega productos', 'Add products');
  String get pasoAgregaResto => _t('desde tu catálogo.', 'from your catalog.');
  String get pasoPrecio => _t('Pon el precio', 'Set the price');
  String get pasoPrecioResto =>
      _t('de cada producto en cada tienda.', 'of each product at each store.');
  String get pasoCompara => _t('Compara', 'Compare');
  String get pasoComparaResto =>
      _t('y descubre dónde sale más barato.', 'and find where it is cheapest.');
  String get pasoPresupuesto =>
      _t('Lleva tu presupuesto', 'Keep to your budget');
  String get pasoPresupuestoResto =>
      _t('y tacha mientras compras.', 'and cross items off as you shop.');
  String get versionPro => _t('Versión Pro', 'Pro version');
  String get ahoraNo => _t('Ahora no', 'Not now');
  String get pasarmeAPro => _t('Pasarme a Pro', 'Go Pro');

  // ─────────────────────────── Guía ───────────────────────────
  String get salir => _t('Salir', 'Exit');
  String get saltarPaso => _t('Saltar paso', 'Skip step');
  String get siguiente => _t('Siguiente', 'Next');
  String get terminar => _t('Terminar', 'Finish');
  String pasoDe(int n, int total) =>
      _t('Paso $n de $total', 'Step $n of $total');

  // ─────────────────────────── Inicio ───────────────────────────
  String get listas => _t('Listas', 'Lists');
  String get catalogo => _t('Catálogo', 'Catalog');
  String get ajustes => _t('Ajustes', 'Settings');
  String get noSeAbrioSelector =>
      _t('No se pudo abrir el selector', "Couldn't open the file picker");
  String get combinarCon => _t('Combinar con', 'Combine with');
  String get listaRecibida => _t('Lista recibida', 'List received');
  String traeProductos(int n) => n == 1
      ? _t('Trae 1 producto.', 'It has 1 product.')
      : _t('Trae $n productos.', 'It has $n products.');
  String get combinarConUnaLista =>
      _t('Combinar con una lista', 'Combine with a list');
  String get agregarComoListaNueva =>
      _t('Agregar como lista nueva', 'Add as a new list');
  String get nuevoProducto => _t('Nuevo producto', 'New product');
  String get cerrarMenu => _t('Cerrar menú', 'Close menu');
  String get importarLista => _t('Importar lista', 'Import list');
  String get nuevaLista => _t('Nueva lista', 'New list');
  String get nuevaListaOImportar =>
      _t('Nueva lista o importar', 'New list or import');

  // ─────────────────────────── Mis listas ───────────────────────────
  String get misListas => _t('Mis listas', 'My lists');
  String get todaviaNoHayListas =>
      _t('Todavía no tienes listas', "You don't have lists yet");
  String get tocaMasParaCrearLista => _t(
    'Toca + para crear tu primera lista.',
    'Tap + to create your first list.',
  );
  String activasN(int n) => _t('Activas · $n', 'Active · $n');
  String compradasN(int n) => _t('Compradas · $n', 'Bought · $n');
  String get sinCompradas =>
      _t('Sin compras terminadas', 'No finished shopping');
  String get aquiVerasCompradas => _t(
    'Aquí verás tus compras terminadas.',
    "Your finished shopping will show up here.",
  );
  String terminadaEl(String fecha) =>
      _t('Terminada el $fecha', 'Finished on $fecha');
  String get sinProductos => _t('Sin productos', 'No products');
  String tePasaste(String monto) =>
      _t('Te pasaste $monto', "You're over by $monto");
  String teQuedanMonto(String monto) => _t('Te quedan $monto', '$monto left');
  String totalEstimadoMonto(String total) =>
      _t('Total estimado $total', 'Estimated total $total');

  // ─────────────────────────── Lista abierta ───────────────────────────
  String get listaNoExiste =>
      _t('Esta lista ya no existe', 'This list no longer exists');
  String get vuelveAMisListas =>
      _t('Vuelve a "Mis listas".', 'Go back to "My lists".');
  String get repetir => _t('Repetir', 'Repeat');
  String get terminarCompra => _t('Terminar compra', 'Finish shopping');
  String get agregarProducto => _t('Agregar producto', 'Add product');
  String get compraTerminadaPendientes => _t(
    'Compra terminada. Lo que faltó está aquí, con los precios de hoy',
    "Shopping finished. What's left is here, with today's prices",
  );
  String get compraTerminada => _t('Compra terminada', 'Shopping finished');
  String quitado(String nombre) => _t('$nombre quitado', '$nombre removed');
  String listaBorrada(String nombre) =>
      _t('Lista "$nombre" borrada', 'List "$nombre" deleted');
  String productoBorrado(String nombre) =>
      _t('$nombre borrado del catálogo', '$nombre deleted from the catalog');
  String get deshacer => _t('Deshacer', 'Undo');

  // ───────────────────── Resumen (RN-90 a RN-97) ─────────────────────

  String get resumen => _t('Resumen', 'Summary');
  String get estimadoConTusPrecios =>
      _t('Estimado con tus precios', 'Estimated with your prices');
  String get esteMes => _t('Este mes', 'This month');
  String masQueMesPasado(int porcentaje) => _t(
    '$porcentaje % más que el mes pasado',
    '$porcentaje% more than last month',
  );
  String menosQueMesPasado(int porcentaje) => _t(
    '$porcentaje % menos que el mes pasado',
    '$porcentaje% less than last month',
  );
  String get igualQueMesPasado =>
      _t('Igual que el mes pasado', 'Same as last month');
  String dentroDelPresupuesto(int dentro, int total) => _t(
    '$dentro de $total dentro del presupuesto',
    '$dentro of $total within budget',
  );
  String get gastoPorMes => _t('Gasto por mes', 'Spending by month');
  String get gastoPorCategoria =>
      _t('Gasto por categoría', 'Spending by category');
  String get preciosQueCambiaron =>
      _t('Precios que cambiaron', 'Prices that changed');
  String get subieron => _t('Subieron', 'Went up');
  String get bajaron => _t('Bajaron', 'Went down');
  String get tiendasQueConvienen =>
      _t('Tiendas que más convienen', 'Best value stores');
  String get loQueMasCompras => _t('Lo que más compras', 'What you buy most');
  String nCompras(int n) =>
      _t(n == 1 ? '1 compra' : '$n compras', n == 1 ? '1 trip' : '$n trips');
  String ganaEnProductos(int n) => _t(
    n == 1 ? 'Más barata en 1 producto' : 'Más barata en $n productos',
    n == 1 ? 'Cheapest for 1 product' : 'Cheapest for $n products',
  );
  String get sinComprasTerminadas =>
      _t('Aún no hay compras terminadas', 'No finished shopping yet');
  String get terminaTuPrimeraCompra => _t(
    'Termina tu primera compra y aquí verás cuánto gastas',
    "Finish your first shopping trip and you'll see what you spend here",
  );
  String get sinDatosTodavia => _t('Sin datos todavía', 'No data yet');
  String get ponPreciosEnDosTiendas => _t(
    'Pon precios del mismo producto en 2 tiendas',
    'Add prices for the same product at 2 stores',
  );
  String get verConPro =>
      _t('Toca para verlo con Pro', 'Tap to see it with Pro');
  String descripcionMes(String mes, String monto) => '$mes: $monto';

  /// "48 %" en español, "48%" en inglés.
  String porcentaje(int valor) => _t('$valor %', '$valor%');
  String porcentajeCambio(int valor) =>
      valor > 0 ? '+${porcentaje(valor)}' : porcentaje(valor);
  String get nombreDeLaLista => _t('Nombre de la lista', 'List name');
  String get compartirLista => _t('Compartir lista', 'Share list');
  String compartirPendientes(int n) => n == 1
      ? _t('Compartir el pendiente', 'Share the pending item')
      : _t('Compartir los $n pendientes', 'Share the $n pending items');
  String get noSeAbrioCompartir =>
      _t('No se pudo abrir el menú Compartir', "Couldn't open the Share menu");
  String get eliminarLista => _t('Eliminar lista', 'Delete list');
  String seBorraLista(String nombre) => _t(
    'Se borra «$nombre» con sus productos. No se puede deshacer.',
    '“$nombre” and its products will be deleted. This can’t be undone.',
  );
  String get tocaParaCambiarNombre =>
      _t('Toca para cambiar el nombre', 'Tap to rename');
  String get masOpciones => _t('Más opciones', 'More options');
  String compraTerminadaEl(String fecha) =>
      _t('Compra terminada el $fecha', 'Shopping finished on $fecha');
  String get dondeComprar => _t('Dónde comprar', 'Where to buy');
  String get listaVacia => _t('La lista está vacía', 'The list is empty');
  String get agregaProductosDelCatalogo =>
      _t('Agrega productos del catálogo.', 'Add products from the catalog.');
  String get tePasastePor => _t('Te pasaste por', "You're over by");
  String get teQuedan => _t('Te quedan', 'Left');
  String tePasas(String monto) =>
      _t('Te pasas $monto', "You'd go over by $monto");
  String sobran(String monto) => _t('Sobran $monto', '$monto to spare');
  String get total => _t('Total', 'Total');
  String get tocaParaVerDetalle =>
      _t('Toca para ver el detalle', 'Tap to see the details');
  String get cuentasDeLaCompra =>
      _t('Cuentas de la compra', 'Shopping summary');
  String get totalEstimado => _t('Total estimado', 'Estimated total');
  String get comprado => _t('Comprado', 'Bought');
  String get faltaComprar => _t('Falta comprar', 'Still to buy');
  String siCompraTodoTePasas(String monto) => _t(
    'Si compras todo te pasas por $monto',
    "If you buy everything you'll be over by $monto",
  );
  String get gastaste => _t('Gastaste', 'You spent');
  String get tePasasteCorto => _t('Te pasaste', 'Over by');
  String get teSobraron => _t('Te sobraron', 'Left over');
  String quedaronSinComprar(int n) => n == 1
      ? _t('Quedó 1 sin comprar', '1 item not bought')
      : _t('Quedaron $n sin comprar', '$n items not bought');
  String terminarSinEllos(int n) => n == 1
      ? _t('Terminar sin él', 'Finish without it')
      : _t('Terminar sin ellos', 'Finish without them');
  String pasarANueva(int n) => n == 1
      ? _t('Pasarlo a una lista nueva', 'Move it to a new list')
      : _t('Pasarlos a una lista nueva', 'Move them to a new list');

  // Fila de un producto.
  String get noAlcanza => _t('no alcanza', 'not enough');
  String noAlcanzaCantidad(String cantidad) =>
      _t('No alcanza · $cantidad', 'Not enough · $cantidad');
  String pistaFila({required bool marcado}) => en
      ? 'Tap to ${marcado ? 'uncross' : 'cross off'}. Long-press to edit'
      : 'Toca para ${marcado ? 'destachar' : 'tachar'}. '
            'Mantén presionado para editar';
  String get ponerPrecio => _t('Poner precio', 'Add price');

  // Hojas de la lista.
  String get cuantoLlevas => _t('¿Cuánto llevas?', 'How much do you have?');
  String get quitarPresupuesto => _t('Quitar presupuesto', 'Remove budget');

  // Agregar productos.
  String get listo => _t('Listo', 'Done');
  String get buscarEnCatalogo =>
      _t('Buscar en el catálogo', 'Search the catalog');
  String get borrarBusqueda => _t('Borrar búsqueda', 'Clear search');
  String get creaTusProductos => _t(
    'Crea tus productos y ponles precio en cada tienda.',
    'Create your products and price them at each store.',
  );
  String get crealoParaAgregar => _t(
    'Créalo para agregarlo a la lista.',
    'Create it to add it to the list.',
  );
  String get crearEnCatalogo =>
      _t('Crear en el catálogo', 'Create in the catalog');
  String crearTextoEnCatalogo(String texto) =>
      _t('Crear «$texto» en el catálogo', 'Create “$texto” in the catalog');
  String agregarNombre(String nombre) => _t('Agregar $nombre', 'Add $nombre');
  String get comprasFrecuentes => _t('Compras frecuentes', 'Frequently bought');

  // ─────────────────────────── Catálogo ───────────────────────────
  String get nombreDeLaTienda => _t('Nombre de la tienda', 'Store name');
  String get tiendas => _t('Tiendas', 'Stores');
  String get aunNoHayTiendas => _t('Aún no hay tiendas.', 'No stores yet.');
  String get activa => _t('Activa', 'Active');
  String get inactiva => _t('Inactiva', 'Inactive');
  String get borrarTienda => _t('Borrar tienda', 'Delete store');
  String get seBorranPreciosTienda => _t(
    'Se borrarán sus precios vigentes e historial.',
    'Its current prices and history will be deleted.',
  );
  String get nuevaTienda => _t('Nueva tienda', 'New store');
  String productosYTiendas(int n) => en
      ? 'Products and $n ${n == 1 ? 'store' : 'stores'}'
      : 'Productos y $n ${n == 1 ? 'tienda' : 'tiendas'}';
  String get productosYTiendasSolo =>
      _t('Productos y tiendas', 'Products and stores');
  String get administrarTiendas => _t('Administrar tiendas', 'Manage stores');
  String get buscarProducto => _t('Buscar producto', 'Search product');
  String get noSePudoCargar => _t('No se pudo cargar', "Couldn't load");
  String get noEstaEnCatalogo =>
      _t('No está en el catálogo', "It's not in the catalog");
  String quieresCrear(String texto) =>
      _t('¿Quieres crear «$texto»?', 'Do you want to create “$texto”?');
  String get crearProducto => _t('Crear producto', 'Create product');
  String get creaAquiTusProductos => _t(
    'Crea aquí tus productos y ponles precio en cada tienda. Después los '
        'agregas a tus listas.',
    'Create your products here and price them at each store. Then add them '
        'to your lists.',
  );
  String get tiendaCreada => _t('Tienda creada', 'Store created');
  String get cambiarPresentacion =>
      _t('Cambiar presentación', 'Change package size');
  String preciosAlHistorial(int n) => n == 1
      ? _t(
          'El precio de 1 tienda está en otra unidad y pasará al historial.',
          'The price at 1 store is in another unit and will move to history.',
        )
      : _t(
          'Los precios de $n tiendas están en otra unidad y pasarán al '
              'historial.',
          'The prices at $n stores are in another unit and will move to '
              'history.',
        );
  String get editarProducto => _t('Editar producto', 'Edit product');
  String get nombreYCategoriaEnListas => _t(
    'El nombre y la categoría también cambian en tus listas activas.',
    'The name and category also change in your active lists.',
  );
  String get productoActualizado =>
      _t('Producto actualizado', 'Product updated');
  String get borrarProducto => _t('Borrar producto', 'Delete product');
  String get seBorranPreciosProducto => _t(
    'Se borrarán sus precios y su historial. En las compras terminadas '
        'queda su nombre. No se puede deshacer.',
    'Its prices and history will be deleted. Finished shopping keeps its '
        'name. This can’t be undone.',
  );
  String get primeroCreaTienda =>
      _t('Primero crea una tienda', 'Create a store first');
  String get precioGuardado => _t('Precio guardado', 'Price saved');
  String get precios => _t('Precios', 'Prices');
  String get opciones => _t('Opciones', 'Options');
  String get productoNoEncontrado =>
      _t('Producto no encontrado', 'Product not found');
  String get masBarato => _t('Más barato', 'Cheapest');
  String get precioPorTienda => _t('Precio por tienda', 'Price by store');
  String get aunNoHayPrecios => _t(
    'Aún no hay precios para este producto.',
    'No prices for this product yet.',
  );
  String get precioViejo => _t('Precio viejo', 'Old price');
  String get precioVigente => _t('Precio vigente', 'Current price');
  String get agregarPrecio => _t('Agregar precio', 'Add price');
  String por(String presentacion) =>
      _t('por $presentacion', 'per $presentacion');

  // ─────────────────────────── Comparador ───────────────────────────
  String get dondeSaleMasBarato =>
      _t('Dónde sale más barato', 'Where is it cheapest');
  String get soloPendientes => _t('Solo pendientes', 'Only pending');
  String get enUnSoloLugar => _t('En un solo lugar', 'In one place');
  String get repartido => _t('Repartido', 'Split');
  String noSePudoComparar(Object error) =>
      _t('No se pudo comparar: $error', "Couldn't compare: $error");
  String get agregaTiendasYPrecios => _t(
    'Agrega tiendas y precios en el Catálogo para comparar.',
    'Add stores and prices in the Catalog to compare.',
  );
  String get ningunProductoConPrecio => _t(
    'Ningún producto de esta lista tiene precio. Agrega precios en el '
        'Catálogo.',
    'No product in this list has a price. Add prices in the Catalog.',
  );
  String get masBaratoMayus => _t('MÁS BARATO', 'CHEAPEST');
  String nDePrecios(int n, int total) =>
      _t('$n de $total precios', '$n of $total prices');
  String faltan(String nombres) => _t('Faltan: $nombres', 'Missing: $nombres');
  String get noHayPreciosParaRepartir => _t(
    'No hay suficientes precios para repartir.',
    'There are not enough prices to split.',
  );
  String repartiendoAhorrarias(String monto) => _t(
    'Repartiendo ahorrarías $monto · Pro',
    'Splitting you would save $monto · Pro',
  );
  String get repartoConPro => _t(
    'El reparto detallado está disponible con Pro.',
    'The detailed split is available with Pro.',
  );
  String get recomendado => _t('RECOMENDADO', 'RECOMMENDED');
  String get noRecomendado => _t('NO RECOMENDADO', 'NOT RECOMMENDED');
  String comprandoEn(int n) => en
      ? 'Buying at $n ${n == 1 ? 'place' : 'places'}'
      : 'Comprando en $n ${n == 1 ? 'lugar' : 'lugares'}';
  String menosQueUnLugar(String monto) =>
      _t('$monto menos que en un solo lugar', '$monto less than in one place');
  String get ahorroNoLlega => _t(
    'El ahorro no llega al mínimo para recomendar repartir.',
    "The savings don't reach the minimum to recommend splitting.",
  );
  String get ningunaTiendaCompleta => _t(
    'Ninguna tienda tiene todos los precios',
    'No store has all the prices',
  );
  String preciosViejosUsados(int n) => n == 1
      ? _t(
          'Este resultado usa 1 precio viejo. Revísalo:',
          'This result uses 1 old price. Check it:',
        )
      : _t(
          'Este resultado usa $n precios viejos. Revísalos:',
          'This result uses $n old prices. Check them:',
        );
  String get sinPrecioEnNinguna =>
      _t('Sin precio en ninguna tienda', 'No price at any store');

  // ─────────────────────────── Ajustes ───────────────────────────
  String get ajusteGuardado => _t('Ajuste guardado', 'Setting saved');
  String get moneda => _t('Moneda', 'Currency');
  String get simboloMoneda => _t('Símbolo de moneda', 'Currency symbol');
  String get cambiarMoneda => _t('Cambiar moneda', 'Change currency');
  String get simboloEjemplo =>
      _t(r'Símbolo (por ejemplo L, $, Q)', r'Symbol (for example L, $, Q)');
  String get preciosNoSeConvierten => _t(
    'Los precios guardados no se convierten; solo cambia el símbolo.',
    "Saved prices aren't converted; only the symbol changes.",
  );
  String get asiSeVeran =>
      _t('Así se verán tus precios', 'This is how your prices will look');
  String get preferencias => _t('Preferencias', 'Preferences');
  String get precioViejoDespues =>
      _t('Precio viejo después de', 'Price is old after');
  String dias(int n) => _t('$n días', '$n days');
  String get diasParaPrecioViejo =>
      _t('Días para precio viejo', 'Days until a price is old');
  String get diasEtiqueta => _t('Días', 'Days');
  String get ahorroMinimoRepartir =>
      _t('Ahorro mínimo para repartir', 'Minimum savings to split');
  String get ahorroMinimo => _t('Ahorro mínimo', 'Minimum savings');
  String get monto => _t('Monto', 'Amount');
  String get maximoTiendasRepartir =>
      _t('Máximo de tiendas al repartir', 'Maximum stores when splitting');
  String nTiendas(int n) => _t('$n tiendas', '$n stores');
  String get maximoTiendas => _t('Máximo de tiendas', 'Maximum stores');
  String get cantidad => _t('Cantidad', 'Quantity');
  String get monedaSoloSimbolo => _t(
    'Cambiar la moneda solo cambia el símbolo. Los precios guardados no se '
        'convierten.',
    "Changing the currency only changes the symbol. Saved prices aren't "
        'converted.',
  );
  String get versionProActiva => _t('Versión Pro activa', 'Pro version active');
  String get versionGratis => _t('Versión gratis', 'Free version');
  String get restaurarCompras => _t('Restaurar compras', 'Restore purchases');
  String get comprarPro => _t('Comprar Pro', 'Buy Pro');
  String get idioma => _t('Idioma', 'Language');
  String get apariencia => _t('Apariencia', 'Appearance');
  String get automatico => _t('Automático', 'Automatic');
  String get modoClaro => _t('Claro', 'Light');
  String get modoOscuro => _t('Oscuro', 'Dark');

  // ─────────────────────────── Splash ───────────────────────────
  String get tocaParaEntrar =>
      _t('Lista de compras. Toca para entrar', 'Shopping list. Tap to enter');
  String get bolsaDeCompras =>
      _t('Bolsa de compras con verduras', 'Shopping bag with vegetables');
  String get tituloSplash => _t('Lista de\ncompras', 'Shopping\nlist');
  String get lemaSplash => _t(
    'Anota, compara y compra sin pasarte',
    'Write it down, compare and shop within budget',
  );
  String version(String v) => _t('Versión $v', 'Version $v');
  String get leche => _t('Leche', 'Milk');
  String get presupuestoEjemplo =>
      _t('Presupuesto L 5,000.00', 'Budget L 5,000.00');
  String get teQuedanEjemplo => _t('Te quedan L 1,350.00', 'L 1,350.00 left');
  String get tituloApp => _t('Lista de compras', 'Shopping List');

  // ───────────────────── Acerca de y créditos (RN-58) ─────────────────────
  String get acercaDe => _t('Acerca de y créditos', 'About and credits');
  String get gratis => _t('Gratis', 'Free');
  String versionYPlan(String version, String plan) =>
      _t('Versión $version · $plan', 'Version $version · $plan');
  String get equipo => _t('Equipo', 'Team');
  String get ideaYDesarrollo => _t('Idea y desarrollo', 'Idea and development');
  String get tipografiasYRecursos =>
      _t('Tipografías y recursos', 'Fonts and resources');
  String get licenciaOfl => 'SIL Open Font License 1.1';
  String get licenciaApache => 'Apache License 2.0';
  String get licencias => _t('Licencias', 'Licenses');
  String get contactoYPrivacidad =>
      _t('Contacto y privacidad', 'Contact and privacy');
  String get contactoYSoporte =>
      _t('Contacto y soporte', 'Contact and support');
  String get politicaDePrivacidad =>
      _t('Política de privacidad', 'Privacy policy');
  String get noSePudoAbrir => _t(
    'No hay una app en el teléfono para abrir esto',
    'There is no app on this phone to open this',
  );
  String piAcerca(String autor) => _t(
    'Tus datos se guardan solo en tu teléfono. © 2026 $autor',
    'Your data stays only on your phone. © 2026 $autor',
  );
}
