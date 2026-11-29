# Control de suscripciones y gastos compartidos

App Flutter para centralizar pagos recurrentes, compras a plazos y divisiones de cuentas. Todo en español y en pesos mexicanos (MXN $).

## Qué hace

- **Inicio:** dashboard con total mensual en suscripciones, próximos cobros en 7 días, cuánto te deben / cuánto debes y cuánto falta por pagar en plazos.
- **Suscripciones:** Netflix, Spotify, YouTube Premium, Gym, Internet y las que agregues. Ciclos semanal, mensual, trimestral y anual. Switch para activar o pausar, botón para marcar pagada (avanza el próximo pago según el ciclo) y deslizar para eliminar. Toca una suscripción para editarla.
- **Plazos:** compras en cuotas (por ejemplo, celular o laptop). Muestra cuotas pagadas / totales, barra de progreso, pagado y restante, y botón para pagar una cuota.
- **Compartidos:** gastos divididos entre personas (renta, super, cena con amigos). Reparto equitativo, balances por persona en verde (le deben) o rojo (debe) y botón para saldar un gasto o una deuda con una persona.

Los datos se guardan en el teléfono con `shared_preferences` como JSON. No usa red ni cuentas: todo es local. La primera vez que se abre, carga datos de ejemplo en español para que se vea cómo funciona.

## Cómo correr

Requisitos: Flutter SDK 3.4 o superior (Dart ^3.4.0).

```bash
cd suscripciones-gastos-flutter
flutter pub get
flutter run
```

Para generar el APK de Android:

```bash
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

## Estructura de carpetas

```text
lib/
  main.dart                  # MaterialApp, tema oscuro verde/azul, 4 pestañas
  models/
    models.dart              # Subscription, InstallmentPurchase, SharedExpense, Person
  providers/
    app_provider.dart        # Estado, persistencia JSON, balances y cálculos
  screens/
    home_screen.dart         # Dashboard
    subscriptions_screen.dart
    installments_screen.dart
    shared_screen.dart
    add_edit_screens.dart    # Formularios para agregar/editar
  widgets/
    widgets.dart             # StatCard, ProgressBar, EmptyState, formato MXN
pubspec.yaml
analysis_options.yaml
```

## Cómo cambiar la moneda

La moneda está centralizada en dos puntos:

1. **Formato de dinero:** en `lib/widgets/widgets.dart`, la función `formatoMoneda` usa `NumberFormat.currency(locale: 'es_MX', symbol: r'$')`. Cambia `locale` y `symbol` ahí para otro país, por ejemplo `locale: 'es_CO', symbol: r'$'` o `locale: 'en_US', symbol: r'US$'`.
2. **Moneda por suscripción:** el campo `moneda` del modelo `Subscription` vale `'MXN'` por defecto. Si cambias el formato, actualiza también ese valor por defecto en `lib/models/models.dart` y en los datos de ejemplo de `lib/providers/app_provider.dart`.

Las fechas se muestran como `dd/MM/yyyy` con `DateFormat('dd/MM/yyyy', 'es_MX')` en el mismo archivo de widgets.

## Dependencias

- `provider ^6.1.2`: manejo de estado.
- `intl ^0.19.0`: formato de moneda y fechas.
- `shared_preferences ^2.2.2`: persistencia local.
- `uuid ^4.0.0`: identificadores únicos.
