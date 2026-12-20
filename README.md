# Lista de compras

App Android en Flutter para Honduras. Paquete: `hn.quasar504.listadecompras`.

- Página: https://edrtorres.github.io/ListaDeCompras/
- Política de privacidad: https://edrtorres.github.io/ListaDeCompras/politica-de-privacidad.html

## Capas (Clean Architecture)

```
lib/
  domain/        Reglas de negocio puras, sin Flutter ni base de datos (RN-03)
    constantes/  Valores configurables de RN-05
    valores/     Dinero (centavos), Cantidad (milésimas), Unidad, Categoría, Moneda
    comun/       Resultado (éxito o fallo), conversión de texto sin double y Fraccion
    entidades/   Lista, producto de lista, producto del catálogo
    reglas/      Cálculo de precios, resumen, orden y sugerencias
    repositorios/ Interfaces que implementa data
    casos_de_uso/ Lo que el usuario puede hacer con sus listas
  data/          Base de datos local con Drift/SQLite (RN-01) y repositorios
  presentation/  Pantallas: tema claro, splash oscuro 3D. No decide reglas.
  app/           Arranque de la app y dependencias (Riverpod)
```

Las dependencias van hacia adentro: `presentation` y `data` usan `domain`; `domain` no usa a nadie.

## Comandos

```
flutter pub get
dart run build_runner build      # regenera el código de la base de datos
flutter test
flutter run
```

## Android

- `minSdk 26`, `compileSdk` y `targetSdk 36`.
- Ícono adaptativo vectorial con capa monocromática (`res/mipmap-anydpi`).
- Splash nativo (`values/styles.xml` y `values-v31/styles.xml`) seguido del splash animado en Flutter.
