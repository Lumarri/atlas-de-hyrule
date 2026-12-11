# Atlas de Hyrule

Guía no oficial de *The Legend of Zelda: Breath of the Wild* para Android. Explora el mapa en español, busca tesoros y marca lo que ya encontraste. Funciona sin conexión.

**[Descargar el APK para Android](https://github.com/Lumarri/atlas-de-hyrule/releases/latest/download/Atlas-de-Hyrule.apk)** · [Descargar en ZIP](https://github.com/Lumarri/atlas-de-hyrule/releases/latest/download/Atlas-Android.zip) · [Ver las versiones](https://github.com/Lumarri/atlas-de-hyrule/releases)

<p>
  <img src="docs/Mapa.png" width="31%" alt="Mapa con los cofres cerca del castillo de Hyrule">
  <img src="docs/Atuendos.png" width="31%" alt="Conjuntos y sus efectos">
  <img src="docs/Guia.png" width="31%" alt="Capítulos de la guía">
</p>

## Instalación en Android

1. Descarga **Atlas-de-Hyrule.apk** en tu teléfono. Si eliges el ZIP, extráelo primero.
2. Abre el APK desde **Descargas** y selecciona **Instalar**.
3. Toca **Abrir** para explorar Hyrule.

La versión 1.0.0 requiere Android 5.0 o posterior. Es una compilación de prueba con firma de depuración. Puedes verificar los archivos con la [lista de sumas SHA-256](https://github.com/Lumarri/atlas-de-hyrule/releases/latest/download/SHA256.txt).

## Uso

- Arrastra el mapa, pellizca para ajustar el zoom o toca dos veces para acercarte. La brújula encuadra todo Hyrule. La mira regresa a la zona central.
- Toca un icono para abrir su ficha. Si el marcador incluye un número, tócalo para acercarte o ver la lista de puntos agrupados. Los puntos próximos a rótulos y controles se revelan al desplazar o ampliar el mapa.
- **Cofres** permite filtrar por región, estado y recompensa. Los cofres que hay dentro de santuarios aparecen en la entrada correspondiente. Su ficha se puede abrir desde el santuario. Las direcciones son aproximadas y se miden en línea recta. Las coordenadas son las del mapa de datos.
- **Atuendos** incluye 31 fichas de conjuntos y prendas con efectos, pistas y accesos a las tiendas, lugares o cofres correspondientes.
- **Guía** contiene ocho capítulos, desde la meseta hasta las cuatro bestias divinas, además de consejos de cocina y exploración.
- **Progreso** permite revisar los hallazgos y favoritos. La app utiliza las preferencias privadas de Android. No necesita cuenta ni lee partidas del juego.
- La lupa busca nombres de lugares, recompensas, atuendos, santuarios y cuadrículas. El botón de ajustes controla las capas, el contenido descargable y el modo experto.

## Cobertura

Hay 1312 cofres de superficie con recompensa identificada y 205 en santuarios. De los 1517 totales, 118 corresponden al modo experto y vienen ocultos hasta que actives esa opción. El contenido descargable aparece activado inicialmente. También se incluyen 120 santuarios base, 16 del DLC, 900 semillas kolog y 15 torres. No se incluyen planos interiores de las bestias divinas ni cofres de minijuegos con resultado variable. Algunas recompensas cambian con el avance en el juego. Los nombres de los santuarios siguen la versión americana y algunas traducciones pueden variar entre ediciones.

## Desarrollo

Se usaron Flutter 3.29.3, Dart 3.7.2, JDK 17 y Android SDK 35. Prepara Flutter y Android SDK y ejecuta en el directorio del proyecto los siguientes comandos.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

El archivo generado queda en `build/app/outputs/flutter-apk/app-release.apk`. Esta configuración usa la firma de depuración local para pruebas. Para publicar tu propia versión, configura en Gradle una clave de distribución privada y revisa los derechos sobre los recursos. Si se reconstruye con otra clave, Android requiere una firma coincidente para actualizar una instalación existente. Desinstalar puede borrar el progreso.

La interfaz usa las clases de `lib/main.dart`, `lib/map.dart`, `lib/catalog.dart` y `lib/details.dart`. Los textos están en `lib/book.dart` y las ilustraciones vectoriales en `lib/art.dart`. Los datos se cargan en `lib/atlas.dart`. Las pruebas de widgets verifican los flujos de navegación y simulan el canal nativo de persistencia.

## Créditos

Guía de aficionados sin afiliación con Nintendo. The Legend of Zelda y sus elementos pertenecen a Nintendo y a sus respectivos titulares.

- [BotW Object Map de ZeldaMods](https://objmap.zeldamods.org/) y [datos de objetos](https://radar.zeldamods.org/) para posiciones, botín, regiones y nombres. Cartografía adaptada de las teselas de ZeldaMods con una nueva paleta de relieve. [Repositorio del mapa](https://github.com/zeldamods/objmap).
- Lora y Nunito Sans de Google Fonts. Se incluyen las licencias SIL Open Font License en `assets/fonts/`.
- Material Icons de Flutter. La aplicación no necesita servicios externos para cargar el mapa.
