# LeakRadar

App Flutter para consultar brechas de datos públicas y verificar si una contraseña aparece en filtraciones. Usa la API de [Have I Been Pwned](https://haveibeenpwned.com) y guarda en el teléfono las brechas que el usuario quiere vigilar.

## Autor

| | |
|---|---|
| **Estudiante** | Javier Cueva |
| **GitHub** | [@javierfcueva](https://github.com/javierfcueva) |
| **Asignatura** | Desarrollo de Aplicaciones Móviles |
| **Docente** | Gregorio Cruz |
| **Institución** | Universidad Ecotec |
| **Colaboradores** | Marco Romero ([@MarkRom](https://github.com/MarkRom)), Wilmer Echeverría ([@wecheverria-ecotec](https://github.com/wecheverria-ecotec)), Josué Chiriboga ([@JoseChiribogaMite](https://github.com/JoseChiribogaMite)) |

## Capturas

| Brechas | Detalle | Vigilancia | Contraseña |
|---|---|---|---|
| ![Lista de brechas](docs/capturas/01_lista.png) | ![Detalle de una brecha](docs/capturas/02_detalle.png) | ![Lista de vigilancia](docs/capturas/03_vigilancia.png) | ![Verificador de contraseñas](docs/capturas/04_contrasena.png) |

Sin conexión, la app muestra el error y el botón **Reintentar**:

<img src="docs/capturas/05_error.png" alt="Estado de error sin conexión" width="220">

## Funcionalidades

- **Brechas:** más de 1.000 brechas con logo, dominio, fecha, cuentas afectadas y aviso si se filtraron contraseñas.
- **Búsqueda y orden:** por empresa o dominio; orden por más recientes, más cuentas o nombre.
- **Filtro por tipo de dato:** muestra solo las brechas que expusieron un tipo de dato (contraseñas, teléfonos...), con cuántas brechas tiene cada uno.
- **Detalle:** cifras, tipos de datos expuestos y descripción del incidente.
- **Vigilancia:** las brechas marcadas se guardan en el teléfono, siguen ahí al reabrir la app y se ven sin conexión.
- **Verificador de contraseñas:** consulta si una contraseña apareció en filtraciones sin enviarla. Solo sale del teléfono el prefijo de 5 caracteres de su hash SHA-1 (k-anonimato), y la pantalla muestra qué se envió y qué se quedó en el teléfono.
- **Carga y errores:** indicador de carga, mensajes para falta de red, error del servidor o exceso de consultas, y botón de reintento.

### Requisitos de la actividad

| # | Requisito | Dónde se cumple |
|---|---|---|
| R1 | Pantallas y navegación | 5 pantallas en `lib/screens/`; barra inferior con 3 pestañas y `Navigator.push` que pasa la brecha al detalle |
| R2 | Consumo de API REST | `http` con `async/await` en `BreachService` y `PasswordService` |
| R3 | Modelos de datos | `Breach.fromJson` y `toJson`, con valores por defecto para campos faltantes |
| R4 | Listas dinámicas | `ListView.builder` con la tarjeta personalizada `BreachCard` |
| R5 | Estados de carga y error | `FutureBuilder` con `LoadingView` y `ErrorView` (botón **Reintentar**) |
| R6 | Persistencia local | `shared_preferences` en `WatchlistService` |
| R7 | Formulario con validación | `Form` y `TextFormField` con 4 reglas en `Validators.password` |
| R8 | Organización del código | `models/`, `services/`, `screens/`, `widgets/`, `utils/` y `theme/`; ninguna pantalla supera 250 líneas |

## Tecnologías y paquetes

- Flutter 3.50 y Dart 3.14
- [`http`](https://pub.dev/packages/http): peticiones a las APIs y `MockClient` para las pruebas
- [`shared_preferences`](https://pub.dev/packages/shared_preferences): lista de vigilancia
- [`crypto`](https://pub.dev/packages/crypto): hash SHA-1 del verificador
- [`intl`](https://pub.dev/packages/intl): formato de números y fechas
- [`flutter_test`](https://api.flutter.dev/flutter/flutter_test/): pruebas unitarias y de widget
- [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons): ícono de la app
- Fuentes Inter y JetBrains Mono (licencia OFL, incluidas en `assets/fonts`)
- APIs: [Have I Been Pwned v3, breaches](https://haveibeenpwned.com/API/v3#AllBreaches) y [Pwned Passwords, range](https://haveibeenpwned.com/API/v3#PwnedPasswords), gratuitas y sin clave

## Cómo clonar y ejecutar

Requisitos: Flutter 3.50 o superior y un emulador o teléfono Android.

```bash
git clone https://github.com/javierfcueva/leakradar.git
cd leakradar
flutter pub get
flutter run
```

Pruebas y análisis estático:

```bash
flutter test
flutter analyze
```

## Investigación: pruebas automatizadas

### Qué problema resuelve

Probar la app a mano después de cada cambio es lento y se olvidan casos. Las pruebas automatizadas son código que verifica otro código: corren con `flutter test` en segundos, sin emulador ni internet, y avisan si un cambio rompió algo. En LeakRadar cubren dos puntos críticos: que el JSON de la API se convierta bien aunque falten campos, y que el verificador nunca envíe la contraseña.

| Tipo | Qué prueba | En LeakRadar |
|---|---|---|
| Unitaria | Una función o clase aislada | Modelo, servicios, vigilancia y validaciones |
| De widget | Un widget: lo construye, simula toques y revisa lo que se ve | Pantalla del verificador de contraseñas |
| De integración | La app completa en un dispositivo | No se usó |

### Instalación y configuración

`flutter_test` viene en `dev_dependencies` en todo proyecto creado con `flutter create`. Las pruebas van en `test/` y sus archivos terminan en `_test.dart`. Para simular el servidor se usa `MockClient`, incluido en el paquete `http` (`package:http/testing.dart`), y para el almacenamiento local, `SharedPreferences.setMockInitialValues`. No hizo falta instalar nada más.

Para cambiar el servidor real por uno simulado, los servicios reciben el cliente HTTP en el constructor:

```dart
BreachService({http.Client? client}) : _client = client ?? http.Client();
```

La app usa el cliente real; las pruebas, un `MockClient`.

### Fragmento de código explicado

Esta prueba comprueba que el verificador aplica k-anonimato:

```dart
test('solo envía el prefijo del hash, nunca la contraseña', () async {
  late http.Request sent;
  final client = MockClient((request) async {
    sent = request;                                   // 1
    return http.Response('$suffix:3', 200);           // 2
  });

  final result = await PasswordService(client: client).check('password'); // 3

  expect(result.timesPwned, 3);                       // 4
  expect(sent.url.path, '/range/$prefix');            // 5
  expect(sent.url.query, isEmpty);
  expect(sent.headers['Add-Padding'], 'true');        // 6
});
```

1. El `MockClient` intercepta la petición y la guarda.
2. Responde como la API real: una línea `SUFIJO:CONTEO`.
3. Se llama al servicio igual que lo hace la pantalla.
4. El servicio encontró el sufijo en la respuesta y devolvió el conteo.
5. La URL solo lleva los 5 primeros caracteres del hash (`5BAA6`); la contraseña y el resto del hash no salen del teléfono.
6. La petición pide relleno, para que el tamaño de la respuesta no revele el prefijo.

Pruebas incluidas (30, todas pasan):

- `test/models/breach_test.dart`: conversión desde JSON, campos faltantes, ida y vuelta `toJson`/`fromJson` y limpieza del HTML.
- `test/services/breach_service_test.dart`: orden por fecha, error 503, respuesta que no es JSON, falta de red y límite de consultas (429).
- `test/services/password_service_test.dart`: división del hash, lectura de la respuesta, privacidad del envío y contraseña no encontrada.
- `test/services/watchlist_service_test.dart`: agregar y quitar, recuperar la lista al recargar y descartar registros dañados.
- `test/utils/breach_filters_test.dart`: conteo de brechas por tipo de dato y filtro por tipo (llegaron con el filtro por tipo de dato).
- `test/utils/validators_test.dart`: las 4 reglas del formulario.
- `test/widgets/password_check_screen_test.dart`: error de validación sin consultar la API, resultado con conteo y prefijo, y error de red con reintento.

### Dificultades encontradas

- **Falso fallo en la prueba de privacidad.** La primera versión revisaba que la URL completa no contuviera `password` y falló, porque el dominio de la API es `api.pwnedpasswords.com`. Se corrigió revisando solo la ruta y la consulta.
- **Código difícil de probar.** Un servicio que crea su propio `http.Client()` no se puede probar sin internet. Los servicios pasaron a recibir el cliente por el constructor, y las validaciones se movieron a la clase `Validators` para probarlas sin construir la pantalla.
- **Estado compartido entre pruebas.** `WatchlistService` es una instancia única, así que una prueba podía heredar datos de otra. Se reinicia en `setUp` con `setMockInitialValues({})` y `load()`.
- **Material como paquete aparte.** En Flutter 3.50 Material se importa desde `package:material_ui/material_ui.dart`, no desde `package:flutter/material.dart` como en la mayoría de los tutoriales.

### Fuentes consultadas

- Flutter. (s. f.). *Testing Flutter apps*. https://docs.flutter.dev/testing/overview
- Flutter. (s. f.). *An introduction to unit testing*. https://docs.flutter.dev/cookbook/testing/unit/introduction
- Flutter. (s. f.). *An introduction to widget testing*. https://docs.flutter.dev/cookbook/testing/widget/introduction
- Dart Team. (s. f.). *MockClient class*. pub.dev. https://pub.dev/documentation/http/latest/testing/MockClient-class.html
- Hunt, T. (s. f.). *Have I Been Pwned: API v3*. https://haveibeenpwned.com/API/v3
- Ali, J. (2018, 21 de febrero). *Validating leaked passwords with k-anonymity*. The Cloudflare Blog. https://blog.cloudflare.com/validating-leaked-passwords-with-k-anonymity/

## Colaboración

| Pull Request | Autor | Mejora | Estado |
|---|---|---|---|
| [#5](https://github.com/javierfcueva/leakradar/pull/5) | Marco Romero | Funcional: filtro de brechas por tipo de dato (issue #4) | Fusionado |
| [#2](https://github.com/javierfcueva/leakradar/pull/2) | Wilmer Echeverría | Calidad: componente accesible `SecurityTipBanner` y pruebas de widget (issue #1) | Cambios solicitados |
| — | Josué Chiriboga | Funcional: compartir una brecha (issue #3) | Sin PR |

## Pendiente

- Actualizar la lista al deslizar hacia abajo.
- Guardar la última lista descargada para abrirla sin conexión.
- Compartir una brecha.

## Uso de IA

Usé Claude como apoyo en cuatro puntos: entender cómo simular respuestas HTTP en las pruebas, generar un primer borrador de las pruebas de los servicios, autocompletar código repetitivo y revisar la ortografía del README. El autocompletado lo usé solo en los campos de `fromJson`/`toJson` del modelo `Breach` y en el mapa de traducciones de los tipos de datos; revisé cada campo contra la respuesta real de la API. Adapté las pruebas a mis clases y a los mensajes de error de la app, y verifiqué que pasaran con `flutter test`. Código asistido: `lib/models/breach.dart` (commit `ce4057c`), `lib/utils/data_class_labels.dart` (commit `0ac0929`), `test/services/breach_service_test.dart` (commit `731208a`) y `test/services/password_service_test.dart` (commit `44b5f94`). La declaración firmada está en la última página del informe.

## Enlaces

- **APK:** [leakradar-v1.1.0.apk](https://github.com/javierfcueva/leakradar/releases/tag/v1.1.0) (en Releases)

---

Datos de brechas: [Have I Been Pwned](https://haveibeenpwned.com), con licencia [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
