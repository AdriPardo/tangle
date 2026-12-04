# Anuncios con AdMob: qué hay que crear

El juego ya lleva AdMob integrado con los **IDs de prueba de Google**. Con ellos
salen anuncios marcados como "Test Ad", no se gana dinero y no hay riesgo de que
AdMob bloquee la cuenta. Para ganar dinero hay que hacer lo siguiente antes de
publicar.

## Qué hace el juego

- **Vídeo con recompensa, "¿Una vida más?"**: al perder en modo infinito, si hay
  un vídeo cargado, sale una oferta con cuenta atrás de 6 s. Si el jugador mira
  el vídeo entero, sigue con 1 vida tras un 3-2-1. Una vez por ronda. No sale en
  el reto diario (para que el ranking diario sea justo) ni en el tutorial.
- **Vídeo con recompensa, "Doblar monedas"**: en la pantalla de resultados, una
  vez por ronda.
- **Intersticial** al salir de resultados (Otra vez o Menú), como mucho uno
  cada 3 rondas y cada 3 minutos, nunca en las 5 primeras partidas de un jugador
  nuevo, nunca al abrir la app y nunca justo después de que haya visto un vídeo
  con recompensa. Ajustable en `AdPolicy.store` (`lib/services/ad_policy.dart`).
- **Quitar anuncios** (compra del otro PR) apaga los intersticiales. Los vídeos
  con recompensa siguen, porque los elige el jugador.
- Sin red o sin vídeo cargado no aparece ningún botón de anuncio.
- La música se silencia mientras hay un anuncio en pantalla.

## Consentimiento

1. Formulario de Google (UMP) para el EEE, Reino Unido y Suiza. Solo aparece
   ahí y solo si falta la respuesta.
2. En iPhone, el aviso de Apple "¿Permitir que TANGLE rastree…?" (ATT).
3. Después se inicia AdMob y se precargan los anuncios.

`TangleServices.requestAdConsent()` hace los tres pasos y la llama la splash en
el primer arranque. Si nadie la ha llamado, se lanza sola al terminar la
primera partida. En los siguientes arranques, si ya está todo decidido, AdMob
arranca en silencio. En Ajustes aparece "Privacidad de anuncios" cuando Google
exige poder cambiar el consentimiento (EEE).

## 1. Crear la cuenta y las apps en AdMob

1. Entra en <https://admob.google.com> con tu cuenta de Google y completa los
   datos de pago y fiscales (sin eso no cobras).
2. **Apps → Añadir app → iOS**. Si ya está en App Store, búscala; si no, di que
   no está publicada y vincúlala después. Nombre: TANGLE.
3. Repite con **Android** (`com.tangleapp.game`).
4. Activa **Vincular a Firebase** en cada app y elige el proyecto `tangle-75a6f`
   (opcional, para ver ingresos junto a la analítica).

## 2. Crear los bloques de anuncios

En cada app (iOS y Android) crea dos bloques:

| Bloque | Formato | Nombre sugerido |
| --- | --- | --- |
| Intersticial | Intersticial | `tangle_between_rounds` |
| Recompensa | Bonificado (Rewarded) | `tangle_reward` (recompensa: 1 "life") |

Copia los IDs (`ca-app-pub-XXXX/YYYY`) en `lib/core/ad_config.dart`:

```dart
static const String _androidInterstitial = 'ca-app-pub-.../...';
static const String _androidRewarded = 'ca-app-pub-.../...';
static const String _iosInterstitial = 'ca-app-pub-.../...';
static const String _iosRewarded = 'ca-app-pub-.../...';
```

Y los **IDs de app** (llevan `~` en vez de `/`):

- iOS: `ios/Runner/Info.plist`, clave `GADApplicationIdentifier`.
- Android: `android/app/src/main/AndroidManifest.xml`, meta-data
  `com.google.android.gms.ads.APPLICATION_ID`.

Mientras pruebas con IDs reales, **no toques tus propios anuncios**: añade tu
móvil en AdMob → Configuración → Dispositivos de prueba.

## 3. Privacidad y mensajes (AdMob → Privacidad y mensajes)

1. **RGPD (Reglamento europeo)**: crea un mensaje, añade las dos apps, idiomas
   español e inglés, enlace a la política:
   <https://tangle-app-5wa.pages.dev/privacy/> y publícalo.
2. **Mensaje de explicación de IDFA (iOS)**: créalo y publícalo. Es la pantalla
   que Google enseña antes del aviso de Apple; mejora el porcentaje de "Permitir".
   Si no lo creas, el juego lanza igualmente el aviso de Apple.

## 4. app-ads.txt

AdMob te da una línea tipo
`google.com, pub-XXXXXXXXXXXXXXXX, DIRECT, f08c47fec0942fa0`. Súbela como
`https://tangle-app-5wa.pages.dev/app-ads.txt` (la web de desarrollador de las
fichas de las tiendas). Sin ese archivo AdMob reduce los anuncios que sirve.

## 5. App Store Connect

- **Privacidad de la app**: añade lo que recoge el SDK de Google para
  *Publicidad de terceros*: Identificadores (ID de dispositivo), Datos de uso
  (interacción con el producto, datos de publicidad), Ubicación aproximada (por
  la IP) y Diagnóstico. Marca **"Se usa para rastrear"** en el ID de dispositivo
  y los datos de publicidad.
- Clasificación por edades: indica que la app contiene anuncios.
- El texto del aviso ATT está en `NSUserTrackingUsageDescription` (Info.plist).

## 6. Google Play Console

- **Contenido de la app → Anuncios**: "Sí, mi app contiene anuncios".
- **ID de publicidad**: declara que se usa para Publicidad o marketing.
- **Seguridad de los datos**: añade "ID de dispositivo u otros identificadores"
  y "Interacciones con la app", compartidos con terceros para publicidad.
- Actualiza el cuestionario de clasificación de contenido.

## 7. Comprobar antes de publicar

- En `lib/core/ad_config.dart`, `AdConfig.usingTestUnits` debe ser false en las
  dos plataformas.
- En TestFlight / prueba interna: perder una partida debe ofrecer "¿Una vida
  más?" y, al cabo de unas rondas, salir un intersticial al pulsar "Otra vez".
- Tras comprar "Quitar anuncios" no deben salir intersticiales.
