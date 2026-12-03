# FerroPro 1.0 — Flutter + Supabase local

Aplicación académica de inventario y comercio de una ferretería. Dos roles (administrador y cliente), 20 productos con fotografías fotorealistas incluidas, 7 categorías y compras registradas en PostgreSQL. No utiliza Supabase Cloud, PHP ni XAMPP.

## 1. Requisitos en Windows

- Flutter SDK (Dart >= 3.5; recomendado Flutter estable reciente) y `flutter` en PATH.
- Android Studio, plugins Flutter/Dart, SDK Android y un emulador Android iniciado desde Device Manager.
- Docker Desktop con WSL2 y motor Linux iniciado.
- Node.js 20+ para utilizar `npx supabase`, o Supabase CLI instalado (Scoop, por ejemplo).
- Internet para la instalación inicial de dependencias e imágenes Docker. Una vez descargadas, la app y el backend son locales.

Comprobar en PowerShell: `flutter doctor -v`, `docker info`, `node -v`, `flutter devices`.

## 2. Primera ejecución (PowerShell)

Extrae el ZIP en una carpeta normal, por ejemplo `C:\Proyectos\FerroPro`. Abre PowerShell **dentro de la carpeta FerroPro**, donde se encuentra `pubspec.yaml`.

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\prepare_android.ps1
.\scripts\start_local.ps1
.\scripts\demo_accounts.ps1
```

El primer script crea la plataforma Android con el Flutter SDK instalado en tu computadora, sin reemplazar el código Dart, incorpora el icono y configura HTTP solo en compilación debug. Esto evita distribuir un wrapper Gradle incompatible con tu SDK. No se requiere crear otro proyecto manualmente. El segundo inicia Supabase, aplica migraciones y seed en una base nueva y genera `local_config.json` con la URL y clave pública. El tercero crea dos cuentas locales de demostración usando la clave administrativa solo desde PowerShell.

Opcional, para que las 20 fotos también aparezcan como objetos en Storage (las copias en assets ya funcionan):

```powershell
.\scripts\upload_seed_photos.ps1
```

Abre Android Studio > File > Open > selecciona la carpeta FerroPro (NO la subcarpeta android). Selecciona el emulador en la barra superior. Ejecuta la configuración `FerroPro local` si Android Studio la reconoce, o usa la terminal integrada:

```powershell
.\scripts\run_local.ps1
```

Si hay varios dispositivos, `flutter devices` y `.\scripts\run_local.ps1 -Device emulator-5554` (reemplaza por el ID real).

### Alternativa manual

Si el CLI está instalado globalmente usa `supabase` en vez de `npx supabase`. Los comandos son, desde la raíz:

```powershell
npx supabase start
npx supabase status
```

Copia **la clave anon (legacy) o publishable** que muestra el estado local; no uses la clave service_role ni secret en Flutter. En Android Studio > Run > Edit Configurations > Additional run args coloca (reemplazando el marcador):

```text
--dart-define=SUPABASE_URL=http://10.0.2.2:54321 --dart-define=SUPABASE_KEY=TU_CLAVE_PUBLICA
```

También se puede ejecutar `flutter run --dart-define=SUPABASE_URL=http://10.0.2.2:54321 --dart-define=SUPABASE_KEY=TU_CLAVE_PUBLICA`.

Si `demo_accounts.ps1` no funciona, registra las dos cuentas desde la app (todos se crean como cliente). En Studio > SQL Editor ejecuta:

```sql
update public.perfiles set rol='admin'
where id=(select id from auth.users where email='admin@ferropro.test');
```

Cierra sesión y vuelve a entrar. No existe un selector de rol accesible al cliente.

## 3. Credenciales demo locales

| Rol | Correo | Contraseña |
|---|---|---|
| Administrador | admin@ferropro.test | FerroAdmin123! |
| Cliente | cliente@ferropro.test | FerroCliente123! |

Son cuentas de prueba que crea `demo_accounts.ps1`, no cuentas en la nube. Si las creas manualmente, puedes elegir tus propias contraseñas. No reutilices estas credenciales en producción.

## 4. Qué incluye

### Administrador

- Dashboard con productos, unidades, stock bajo, valor de inventario al costo, pedidos abiertos, ventas entregadas y ganancia bruta de pedidos entregados.
- CRUD completo de productos con código, nombre, categoría, marca, descripción, costo, precio, stock, mínimo, unidad y foto.
- Eliminación física para productos sin ventas; archivo para productos que ya tienen pedidos (conserva el historial).
- Gestión de categorías, clientes, movimientos, pedidos, cambios de estado y cancelación con devolución de stock.
- Subida de fotos nuevas a Supabase Storage desde galería.

### Cliente

- Registro/login, catálogo, categorías, búsqueda, filtros y ordenamiento.
- Ficha de producto, favoritos persistentes, carrito persistente, compra, historial y seguimiento.
- Perfil, modo claro/oscuro y cierre de sesión.
- Pago en efectivo al recoger: se registra un pedido real, NO un cobro electrónico real. El stock se reserva/descuenta al confirmar y se restaura si el administrador cancela. Ventas y ganancias se reconocen cuando el pedido se marca entregado.

## 5. Demostración para el ingeniero

En Chrome abre **http://127.0.0.1:54323** (Supabase Studio). En Table Editor abre `productos`. Ten el emulador Android al lado.

| Prueba | En Android | En Supabase Studio |
|---|---|---|
| Create | Admin crea `PRUEBA-001` con 10 unidades | Aparece una fila en productos |
| Read | Admin consulta o busca el producto | Coinciden nombre y precio |
| Update | Cambia existencias a 20 | stock pasa de 10 a 20; movimiento +10 |
| Delete | Elimina el producto de prueba sin pedidos | Desaparece la fila |
| Compra | Cliente compra 2 martillos FP-005 | Aparece pedido y detalle; stock baja 25 a 23 si era la primera compra |
| Seguridad | Cliente consulta su catálogo y pedidos | RLS impide editar inventario y ver pedidos ajenos |
| Cancelar | Admin cancela pedido pendiente | Estado cancelado; stock vuelve a 25 si no hubo otros movimientos |
| Entregar | Admin cambia pendiente > preparando > listo > entregado | Estado entregado; dashboard cuenta la venta y ganancia |

Si Studio no cambia automáticamente, pulsa Refresh o recarga el navegador. En Flutter usa el botón actualizar o desliza hacia abajo. No se afirma sincronización push automática: esta versión consulta datos reales mediante API y recarga tras operaciones propias; los cambios externos se consultan al volver a abrir la sección o actualizar.

## 6. Direcciones locales

- Studio en navegador: `http://127.0.0.1:54323`
- API desde Windows: `http://127.0.0.1:54321`
- API desde emulador Android: `http://10.0.2.2:54321` (alias del localhost de tu computadora, no Supabase Cloud).
- PostgreSQL: puerto 54322; Mailpit/inbucket: puerto 54324, si está habilitado.

Para dispositivo físico, `10.0.2.2` no funciona. La alternativa de desarrollo es `adb reverse tcp:54321 tcp:54321` con USB debugging y ejecutar Flutter pasando `SUPABASE_URL=http://127.0.0.1:54321`; no expongas el backend local a Internet. La configuración principal de este proyecto es para el emulador.

## 7. Base de datos y seguridad

`supabase/migrations/20261201000100_ferropro.sql` crea 10 tablas públicas: perfiles, categorias, productos, costos_producto, pedidos, detalle_pedido, costos_pedido, carrito, favoritos, movimientos_inventario. Los usuarios de Auth están en `auth.users`; las fotos de Storage en `storage.objects`.

`supabase/seed.sql` crea 20 productos, costos y 7 categorías. Precios, existencias, marcas y descripciones son datos académicos de ejemplo. Las fotografías de catálogo son imágenes fotorealistas generadas por IA, no fotografías de productos comerciales concretos. No hay marcas de agua ni texto de IA en la interfaz. Las 20 fotos son archivos JPEG independientes.

El rol se asigna desde una cuenta administrativa de base de datos. RLS y grants bloquean modificaciones directas del inventario, costos y pedidos por clientes. `comprar_carrito` valida stock y precios en PostgreSQL, bloquea filas de productos y registra pedido/detalle/stock en una transacción. `cambiar_estado` restaura stock al cancelar, una sola vez. Los costos son separados del catálogo del cliente. Las fotos de productos son públicas dentro del servidor local para servir el catálogo; solo el administrador puede subirlas.

## 8. Mantenimiento y verificación

```powershell
npx supabase status
npx supabase stop
# Para volver a iniciar sin borrar información:
npx supabase start
flutter analyze
flutter test
```

No uses `npx supabase db reset` si quieres conservar ventas y productos creados: borra y recrea la base local. Si necesitas reiniciar datos de demostración, ejecuta ese comando deliberadamente y vuelve a ejecutar demo_accounts.ps1 y opcionalmente upload_seed_photos.ps1.

Si `supabase start` encuentra puertos ocupados, detén el otro proyecto local o cambia los puertos en config.toml y actualiza la configuración Flutter. Si falla por Docker, abre Docker Desktop y revisa `docker info`. Si hay incompatibilidad de SDK, revisa `flutter doctor -v` y comparte el error exacto. `scripts/prueba_compra.sql` permite ensayar checkout desde Studio con rollback; requiere las cuentas demo y un martillo con al menos dos unidades.

## 9. Estructura

```
lib/main.dart       Inicialización Supabase
lib/app.dart        Tema, login, registro y selección de rol
lib/data.dart       Consultas, carrito, Storage y llamadas RPC
lib/admin.dart      Dashboard, inventario, categorías y registros
lib/shop.dart       Tienda, detalle, favoritos y carrito
lib/orders.dart     Pedidos, seguimiento y transiciones
lib/widgets.dart    Componentes reutilizables y perfil
assets/products/    20 fotografías JPEG
assets/launcher/    Iconos Android por densidad
supabase/           Config local, migración y seed
scripts/            Instalación, ejecución, cuentas y carga de fotos
```

Estado de entrega: código fuente, assets, SQL y scripts preparados. Se comprobó estáticamente la correspondencia de imágenes, seed y delimitadores Dart. No se ejecutó `flutter analyze`, `flutter test`, compilación APK ni `supabase start` en el entorno de creación porque no estaban instalados Flutter, Android SDK, Docker ni Supabase CLI; la primera validación integrada se realiza en tu PC. Los scripts PowerShell tampoco fueron ejecutados aquí. El módulo no incluye pasarela bancaria, APK precompilado, despliegue público ni sincronización push. Es un proyecto de desarrollo local, no listo para producción.

Documentación oficial:
- https://supabase.com/docs/guides/local-development/cli/getting-started
- https://supabase.com/docs/guides/getting-started/quickstarts/flutter
- https://developer.android.com/studio/run/emulator-networking-address
- https://supabase.com/docs/guides/database/postgres/row-level-security
