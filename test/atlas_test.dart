import 'package:atlas_hyrule/atlas.dart';
import 'package:atlas_hyrule/main.dart';
import 'package:atlas_hyrule/map.dart';
import 'package:atlas_hyrule/book.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  String local = '{}';
  setUp(() {
    local = '{}';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(Atlas.channel, (c) async {
          if (c.method == 'load') return local;
          local = c.arguments;
          return null;
        });
  });
  test(
    'Todos los puntos, conjuntos y rutas tienen referencias válidas',
    () async {
      final a = await Atlas.load();
      expect(a.chests.length, 1517);
      expect(a.shrines.length, 136);
      expect(a.chests.where((p) => p.shrine.isNotEmpty).length, 205);
      expect(a.index.length, a.points.length);
      expect(a.points.where((p) => p.kind == 'k').length, 900);
      for (final p in a.points) {
        expect(p.xy.dx.abs(), lessThan(5120));
        expect(p.xy.dy.abs(), lessThan(4096));
        if (p.shrine.isNotEmpty) {
          expect(a.index[p.shrine]?.xy, p.xy);
        }
      }
      for (final o in outfits) {
        expect(
          a.index.containsKey(o.source) ||
              a.chests.any((v) => v.key.contains('Armor_${o.source}_')),
          isTrue,
          reason: o.name,
        );
      }
      expect(
        chapters.expand((c) => c.stops).every(a.index.containsKey),
        isTrue,
      );
      a.dlc = false;
      expect(a.shrines.where(a.enabled).length, 120);
      expect(a.chests.where(a.enabled).any((p) => p.master || p.dlc), isFalse);
      expect(simple('MÁSCARA de Kólog'), 'mascaradekolog');
    },
  );
  testWidgets('Navegar, buscar un cofre, guardar y localizar en el mapa', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    final a = await t.runAsync(() => Atlas.load());
    await t.pumpWidget(AtlasApp(a!));
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.byTooltip('Acercar'));
    await tap(find.byTooltip('Alejar'));
    await tap(find.byTooltip('Filtros del mapa'));
    await tap(find.text('Kolog'));
    await tap(find.text('Listo'));
    expect(a.layers, contains('k'));
    await tap(find.byTooltip('Buscar en el atlas'));
    await t.enterText(find.byType(TextField), 'escudo hyliano');
    await t.pumpAndSettle();
    await tap(find.text('Escudo hyliano'));
    await tap(find.byTooltip('Guardar en favoritos'));
    await tap(find.text('Marcar como encontrado'));
    expect(a.done.length, 1);
    await tap(find.text('Ver en el mapa'));
    expect(find.text('Escudo hyliano'), findsOneWidget);
    final reloaded = await t.runAsync(() => Atlas.load());
    expect(reloaded!.stars, a.stars);
    expect(reloaded.done, a.done);
    expect(reloaded.layers, a.layers);
    await tap(find.text('Cofres').last);
    await t.enterText(find.byType(TextField), 'Máscara de Majora');
    await t.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Máscara de Majora'), findsOneWidget);
    await tap(find.text('Atuendos').last);
    await tap(find.text('Trepador'));
    expect(find.text('Pañuelo de escalada'), findsOneWidget);
    await tap(find.text('Pañuelo de escalada'));
    await tap(find.text('Ver en el mapa'));
    expect(find.text('Pañuelo de escalada'), findsOneWidget);
    await tap(find.text('Guía'));
    await tap(find.text('De la meseta a la paravela'));
    expect(find.text('Santuario de Oman Au'), findsOneWidget);
  });
  testWidgets('Diseño compacto, tableta y orientación horizontal', (t) async {
    final a = await t.runAsync(() => Atlas.load());
    t.view.devicePixelRatio = 1;
    for (final size in [
      const Size(320, 600),
      const Size(844, 390),
      const Size(1024, 780),
    ]) {
      t.view.physicalSize = size;
      await t.pumpWidget(AtlasApp(a!));
      await t.pumpAndSettle();
      expect(find.byType(World), findsOneWidget);
      await t.drag(find.byType(World), const Offset(-150, 30));
      await t.pumpAndSettle();
      for (final section in [
        'Progreso',
        'Cofres',
        'Atuendos',
        'Guía',
        'Mapa',
      ]) {
        await t.tap(find.text(section).last);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
    }
  });

  testWidgets('Abrir un lugar y el grupo de cofres de la meseta', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(400, 840);
    final a = (await t.runAsync(() => Atlas.load()))!;
    await t.pumpWidget(AtlasApp(a));
    await t.pumpAndSettle();
    await t.tap(find.text('Castillo de Hyrule').last);
    await t.pump(const Duration(milliseconds: 350));
    await t.pumpAndSettle();
    expect(find.text('Ver en el mapa'), findsOneWidget);
    await t.tap(find.text('Ver en el mapa'));
    await t.pumpAndSettle();
    final world = t.state<WorldState>(find.byType(World));
    expect(world.target?.id, 'HyruleCastle');
    final first = a.chests.firstWhere((p) => p.name == 'Pantalón viejo');
    world.focus(first);
    await t.pumpAndSettle();
    world.clear();
    await t.pumpAndSettle();
    await t.tapAt(t.getTopLeft(find.byType(World)) + world.screen(first.xy));
    await t.pump(const Duration(milliseconds: 350));
    await t.pumpAndSettle();
    expect(find.text('Camisa vieja'), findsOneWidget);
    expect(find.text('Pantalón viejo'), findsOneWidget);
    await t.tap(find.text('Camisa vieja'));
    await t.pumpAndSettle();
    expect(find.text('Ver en el mapa'), findsOneWidget);
  });
}
