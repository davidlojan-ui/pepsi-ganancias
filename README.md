# Pepsi Ganancias

App móvil (Android) para controlar la ganancia diaria de una distribuidora
Pepsi. Funciona 100% sin internet: todo se guarda localmente en el
teléfono con Hive. No hay servidores, no hay cuentas, no hay nube.

## ⚠️ Antes de compilar — pasos obligatorios

Este proyecto fue escrito directamente como código fuente Flutter en un
entorno sin el SDK de Flutter instalado, así que **no pudo compilarse ni
ejecutarse aquí** para verificarlo end-to-end. Antes de usarlo, sigue
estos pasos en tu computadora (con Flutter instalado):

```bash
# 1. Entra a la carpeta del proyecto
cd pepsi_ganancias

# 2. Genera las carpetas de plataforma (android/, ios/) que Flutter
#    necesita para compilar. Como este proyecto no las incluye, usa
#    "flutter create ." para generarlas sobre esta misma carpeta sin
#    tocar el código de lib/ que ya está escrito:
flutter create . --project-name pepsi_ganancias --org com.tudistribuidora

# 3. Instala las dependencias
flutter pub get

# 4. Conecta tu teléfono Android (con depuración USB activada) y ejecuta
flutter run

# 5. Cuando estés conforme, genera el APK de instalación
flutter build apk --release
# El archivo queda en build/app/outputs/flutter-apk/app-release.apk
```

Si `flutter pub get` o el build señalan algún error de sintaxis puntual,
es normal en código escrito a mano sin compilador a la vista: son fáciles
de corregir (normalmente un import o un tipo). Pégame el mensaje de error
exacto y lo resolvemos.

## Qué hace la app

- **Productos**: catálogo con precio Cliente y precio Mayorista. Desde
  cada producto administras qué proveedores lo venden y a qué precio de
  compra (pestaña "Proveedores" dentro de la misma sección).
- **Registrar ventas**: pantalla principal. Elige Cliente/Mayorista,
  toca "+", elige producto (buscador), elige proveedor (se sugiere el
  último usado para ese producto), ingresa cantidad. La app calcula
  compra, venta y ganancia automáticamente. Nunca escribes precios a mano.
- **Historial**: al presionar "Finalizar día" el resumen del día pasa a
  Historial de forma permanente, con los precios exactos usados ese día
  (si luego cambias un precio de proveedor, las ventas pasadas no se
  alteran).
- **Configuración**: moneda, exportar/importar respaldo (archivo .json),
  eliminar toda la información.

## Arquitectura

```
lib/
  core/            → constantes, tema visual, utilidades (fechas, moneda, IDs)
  models/           → clases de datos: Product, Supplier, SupplierPrice,
                       SaleItem, DayRecord, AppSettings, CustomerType
  database/         → Hive: TypeAdapters escritos a mano (sin build_runner)
                       y apertura/registro de las cajas (boxes)
  repositories/     → una interfaz abstracta + implementación Hive por
                       cada entidad (fácil de reemplazar a futuro, p. ej.
                       por sincronización en la nube)
  services/         → lógica de negocio pura: cálculo de ganancias
                       (SalesCalculatorService) y respaldo (BackupService)
  controllers/      → StateNotifiers de Riverpod que conectan
                       repositorios/servicios con la interfaz
  screens/          → una carpeta por pestaña (products, sales, history,
                       settings) + home_screen.dart con la navegación
                       inferior de 4 pestañas
  widgets/          → componentes reutilizables (botones grandes, diálogo
                       de confirmación, texto de moneda, estado vacío)
```

### Por qué los TypeAdapters de Hive están escritos a mano

Normalmente Hive genera los adapters con `build_runner` a partir de
anotaciones `@HiveType`/`@HiveField`. Como este entorno no puede ejecutar
`build_runner`, los adapters se escribieron manualmente en
`lib/database/adapters/`. Funcionan igual, pero si en el futuro agregas un
campo nuevo a un modelo, debes actualizar también su adapter a mano
(agregar el índice de campo correspondiente en `read`/`write`).

### Pensado para crecer

La separación en capas (modelos / repositorios / servicios / controllers)
está lista para agregar sin reescribir nada: inventario físico, múltiples
bodegas, estadísticas semanales/mensuales, dashboard con gráficos,
clientes frecuentes, cuentas por cobrar, exportación a Excel/PDF, respaldo
en la nube, sincronización entre dispositivos, escáner de código de
barras. Ninguna de estas funciones está implementada todavía — solo el
terreno está preparado.

## Persistencia de datos

Todo vive en Hive (base de datos local basada en archivos binarios en el
almacenamiento propio de la app). Cerrar la app, reiniciar el teléfono o
quedarse sin batería no borra nada. El único borrado posible es manual,
desde Configuración → "Eliminar toda la información", con confirmación.
