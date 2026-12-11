import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'art.dart';
import 'atlas.dart';
import 'book.dart';
import 'map.dart';
part 'catalog.dart';
part 'details.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: deep,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: deep,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(AtlasApp(await Atlas.load()));
}

class AtlasApp extends StatelessWidget {
  const AtlasApp(this.atlas, {super.key});
  final Atlas atlas;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Atlas de Hyrule',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: teal,
        surface: paper,
        primary: teal,
        onSurface: deep,
      ),
      scaffoldBackgroundColor: paper,
      fontFamily: 'Nunito',
      dividerColor: border,
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: paper,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: teal,
          minimumSize: const Size(100, 48),
          textStyle: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    ),
    home: Home(atlas),
  );
}

class Home extends StatefulWidget {
  const Home(this.atlas, {super.key});
  final Atlas atlas;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final mapKey = GlobalKey<WorldState>();
  final updates = ValueNotifier(0);
  final chestSearch = TextEditingController();
  Atlas get a => widget.atlas;
  int tab = 0;
  String? region;
  String chestFilter = 'Todos';
  bool showFound = false;
  static const tabs = ['Mapa', 'Cofres', 'Atuendos', 'Guía', 'Progreso'];
  static const navIcons = [
    Icons.map_outlined,
    Icons.inventory_2_outlined,
    Icons.checkroom_rounded,
    Icons.menu_book_rounded,
    Icons.bookmarks_outlined,
  ];
  @override
  void dispose() {
    chestSearch.dispose();
    updates.dispose();
    super.dispose();
  }

  void change(VoidCallback fn, {bool save = false}) {
    setState(fn);
    updates.value++;
    if (save) a.save();
  }

  void layer(String k) => change(() {
    if (!a.layers.add(k)) a.layers.remove(k);
    mapKey.currentState?.clear();
  }, save: true);
  void mark(String id) => change(() {
    if (!a.done.add(id)) a.done.remove(id);
  }, save: true);
  void star(String id) => change(() {
    if (!a.stars.add(id)) a.stars.remove(id);
  }, save: true);
  void locate(Point p) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    FocusScope.of(context).unfocus();
    change(() => tab = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mapKey.currentState?.focus(p);
    });
  }

  void selectTab(int i) {
    FocusScope.of(context).unfocus();
    setState(() => tab = i);
  }

  @override
  Widget build(BuildContext context) {
    final short = MediaQuery.sizeOf(context).height < 520;
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (pop, result) {
        if (!pop) selectTab(0);
      },
      child: Scaffold(
        backgroundColor: deep,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: short ? 55 : 73,
                child: Padding(
                  padding: const EdgeInsets.only(left: 15, right: 7),
                  child: Row(
                    children: [
                      glyph('logo', short ? 35 : 44),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Atlas de Hyrule',
                                  style: serif(short ? 21 : 24, color: pale),
                                ),
                                if (!short)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 3),
                                    child: Text(
                                      'BREATH OF THE WILD',
                                      style: TextStyle(
                                        color: gold,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 2.1,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Buscar en el atlas',
                        icon: const Icon(
                          Icons.search_rounded,
                          color: pale,
                          size: 28,
                        ),
                        onPressed: search,
                      ),
                      IconButton(
                        tooltip: 'Filtros del mapa',
                        icon: const Icon(
                          Icons.tune_rounded,
                          color: pale,
                          size: 25,
                        ),
                        onPressed: settings,
                      ),
                    ],
                  ),
                ),
              ),
              Container(color: gold.withValues(alpha: .68), height: 1),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Offstage(
                      offstage: tab != 0,
                      child: World(
                        key: mapKey,
                        atlas: a,
                        toggle: layer,
                        open: details,
                        group: group,
                      ),
                    ),
                    if (tab != 0)
                      ColoredBox(
                        color: paper,
                        child: switch (tab) {
                          1 => chestList(),
                          2 => wardrobe(),
                          3 => guide(),
                          _ => progress(),
                        },
                      ),
                  ],
                ),
              ),
              if (MediaQuery.viewInsetsOf(context).bottom == 0)
                Container(
                  height: short ? 55 : 72,
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0x997d907b))),
                  ),
                  child: Row(
                    children: [
                      for (int i = 0; i < tabs.length; i++)
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: tab == i,
                            child: InkWell(
                              onTap: () => selectTab(i),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (tab == i)
                                    Positioned(
                                      top: 0,
                                      child: Container(
                                        width: 43,
                                        height: 3,
                                        decoration: const BoxDecoration(
                                          color: gold,
                                          borderRadius: BorderRadius.vertical(
                                            bottom: Radius.circular(4),
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Color(0x88f4d493),
                                              blurRadius: 12,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        navIcons[i],
                                        color:
                                            tab == i
                                                ? gold
                                                : const Color(0xffb5c6c5),
                                        size: short ? 21 : 25,
                                      ),
                                      SizedBox(height: short ? 2 : 5),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          tabs[i],
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color:
                                                tab == i
                                                    ? gold
                                                    : const Color(0xffc3d0cf),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void sheet(Widget Function(BuildContext) content, {double? fraction}) {
    FocusScope.of(context).unfocus();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: false,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder:
          (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight:
                      MediaQuery.sizeOf(context).height * (fraction ?? .88),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 11),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Flexible(
                      child: ValueListenableBuilder(
                        valueListenable: updates,
                        builder:
                            (ctx, _, __) =>
                                fraction == null
                                    ? SingleChildScrollView(
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        0,
                                        20,
                                        22,
                                      ),
                                      child: content(ctx),
                                    )
                                    : content(ctx),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget headline(
    String title, {
    String? label,
    Widget? leading,
    Widget? trailing,
  }) => Row(
    children: [
      if (leading != null) ...[leading, const SizedBox(width: 12)],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label != null) eyebrow(label),
            Text(title, style: serif(23)),
          ],
        ),
      ),
      if (trailing != null) trailing,
    ],
  );
  Widget eyebrow(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w900,
        color: teal,
        letterSpacing: 1.3,
      ),
    ),
  );
  Widget imageBadge(String k, {double size = 48}) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: deep,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: inks[k] ?? gold, width: 1.5),
    ),
    child: Center(child: glyph(k, size * .76)),
  );
  Widget note(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Text(
      text,
      style: const TextStyle(
        color: deep,
        height: 1.48,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
  Widget bookmark(String id) => IconButton(
    tooltip:
        a.stars.contains(id) ? 'Quitar de guardados' : 'Guardar en favoritos',
    icon: Icon(
      a.stars.contains(id) ? Icons.bookmark : Icons.bookmark_border_rounded,
      color: teal,
    ),
    onPressed: () => star(id),
  );
  Widget toggleDone(String id) => IconButton(
    tooltip:
        a.done.contains(id) ? 'Marcar pendiente' : 'Marcar como encontrado',
    onPressed: () => mark(id),
    icon: Icon(
      a.done.contains(id)
          ? Icons.check_circle_rounded
          : Icons.radio_button_unchecked_rounded,
      color: a.done.contains(id) ? teal : const Color(0xff8b9a94),
      size: 25,
    ),
  );
  Widget tile(Point p, {bool track = true}) => ListTile(
    onTap: () => details(p),
    contentPadding: const EdgeInsets.only(left: 4),
    minLeadingWidth: 38,
    horizontalTitleGap: 10,
    leading: imageBadge(p.gear ? 'a' : p.kind, size: 41),
    title: Text(
      p.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: deep,
      ),
    ),
    subtitle: Text(
      '${p.master
          ? "Experto · "
          : p.dlc
          ? "DLC · "
          : ""}${a.location(p)}',
      style: const TextStyle(color: muted, fontSize: 13),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    trailing:
        track
            ? toggleDone(p.id)
            : const Icon(Icons.chevron_right_rounded, color: muted),
  );
  Widget empty(String title, String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        glyph('rose', 52),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: serif(19)),
        const SizedBox(height: 6),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: muted),
        ),
      ],
    ),
  );
}
