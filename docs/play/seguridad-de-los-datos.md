# Formulario de seguridad de los datos · Google Play

Respuestas para Play Console (Política y programas > Contenido de la app > Seguridad de los datos), revisadas contra el código de la versión 1.0.0 (2026-12-21).

## Qué hace la app con los datos (base de las respuestas)

- Todo (listas, catálogo, tiendas, precios, presupuesto, ajustes) se guarda **solo en la base de datos del teléfono** (RN-01). No hay servidor, cuenta ni registro.
- **No hay** anuncios, analítica, informes de fallos ni SDK de terceros que envíen datos.
- Permisos de la versión release: `INTERNET` y `ACCESS_NETWORK_STATE` (los usa la biblioteca de Google Play Billing) y `com.android.vending.BILLING` (compra de Pro). No pide ubicación, contactos, cámara, micrófono ni archivos.
- **Compra de Pro**: la hace Google Play. La app solo pregunta a Google Play si el usuario ya compró Pro; no envía nada a un servidor propio.
- **Compartir lista**: el usuario elige compartir y la app abre el menú Compartir de Android con un archivo JSON. Google considera que una transferencia que el usuario inicia de esta forma **no** es "compartir datos".
- **Importar lista**: el usuario elige el archivo; se lee en el teléfono.
- **Contacto y política de privacidad**: se abren en la app de correo y en el navegador cuando el usuario los toca.
- **Copia de seguridad de Android**: `allowBackup` está activado (valor por defecto). Si el usuario tiene activada la copia de seguridad, Android puede incluir la base de datos en la copia de su cuenta de Google, cifrada por el sistema. La política de privacidad ya lo explica. Esto lo maneja Android, no la app, así que no se declara como recolección.

## Respuestas

### Recolección y seguridad de los datos

| Pregunta | Respuesta |
|---|---|
| ¿Tu app recopila o comparte alguno de los tipos de datos del usuario requeridos? | **No** |

Al responder **No**, Play Console no pregunta por el cifrado en tránsito ni por la eliminación de datos, y la ficha muestra "No se recopilan datos" y "No se comparten datos con terceros".

> Por qué "No": según Google, un dato se "recopila" solo si sale del teléfono hacia el desarrollador o un tercero. Aquí nada sale del teléfono por iniciativa de la app. La compra la procesa Google Play y la app no guarda ni envía datos de pago.

### Otras secciones de "Contenido de la app" (relacionadas)

| Sección | Respuesta |
|---|---|
| Política de privacidad | https://edrtorres.github.io/ListaDeCompras/politica-de-privacidad.html |
| Anuncios | No contiene anuncios |
| Acceso a la app | Todas las funciones están disponibles sin acceso especial (no hay inicio de sesión) |
| Público objetivo | 18 años o más (recomendado: una app de compras con pagos dentro de la app; evita los requisitos de la política de familias) |
| Clasificación del contenido | Cuestionario IARC, categoría "Utilidad, productividad, comunicación u otra"; responder **No** a violencia, sexo, lenguaje, drogas, apuestas, interacción entre usuarios, compartir ubicación y compras de bienes digitales **Sí** (Pro) |
| App de noticias / gubernamental / salud / préstamos | No |
| ID de publicidad | La app **no** usa el ID de publicidad |

## Cuándo hay que cambiar estas respuestas

Si en el futuro se agrega algo de esto, hay que actualizar el formulario **y** la política de privacidad antes de publicar:

- analítica o informes de fallos (por ejemplo Firebase Crashlytics);
- anuncios;
- cuentas, sincronización o un servidor propio;
- cualquier permiso nuevo (ubicación, cámara, contactos…).
