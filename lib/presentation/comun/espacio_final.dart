import 'package:flutter/widgets.dart';

/// Espacio al final de una lista para que el último elemento se pueda subir
/// por encima del menú inferior, del botón flotante y de los botones de
/// Android, sea cual sea el teléfono (gestos o 3 botones).
double espacioFinal(BuildContext context, {double extra = 96}) =>
    MediaQuery.paddingOf(context).bottom + extra;
