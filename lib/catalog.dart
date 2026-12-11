part of 'main.dart';

extension _Catalog on _HomeState {
  Widget panel(Widget child, {bool dark = false, EdgeInsets? padding}) =>
      Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: padding ?? const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: dark ? deep : const Color(0xfffffef9),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: dark ? deep : border),
        ),
        child: child,
      );
  Widget countBar(String icon, String title, Iterable<Point> pool) {
    final total = pool.length;
    final amount = pool.where((p) => a.done.contains(p.id)).length;
    return panel(
      Row(
        children: [
          glyph(icon, 42),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(title, style: serif(16, color: pale))),
                    Text(
                      '$amount / $total',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: gold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: total == 0 ? 0 : amount / total,
                  color: inks[icon] ?? gold,
                  backgroundColor: Colors.white12,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(5),
                ),
              ],
            ),
          ),
        ],
      ),
      dark: true,
    );
  }

  Widget chestList() {
    final key = simple(chestSearch.text);
    final all = a.chests.where(a.enabled).toList();
    final subset =
        all
            .where(
              (p) =>
                  (region == null || p.region == region) &&
                  a.searchText[p.id]!.contains(key) &&
                  switch (chestFilter) {
                    'Pendientes' => !a.done.contains(p.id),
                    'Encontrados' => a.done.contains(p.id),
                    'En santuarios' => p.shrine.isNotEmpty,
                    'Con atuendos' => p.gear,
                    _ => true,
                  },
            )
            .toList();
    return CustomScrollView(
      key: const PageStorageKey('chests'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headline('Cofres', label: 'Tesoros de Hyrule'),
                const SizedBox(height: 16),
                countBar('c', 'Encontrados', all),
                field(
                  'Buscar recompensa o región',
                  (v) => change(() {}),
                  controller: chestSearch,
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final title in [
                        'Todos',
                        'Pendientes',
                        'Encontrados',
                        'En santuarios',
                        'Con atuendos',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            showCheckmark: false,
                            label: Text(
                              title,
                              style: TextStyle(
                                color:
                                    chestFilter == title ? Colors.white : deep,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            selected: chestFilter == title,
                            selectedColor: teal,
                            onSelected:
                                (_) => change(() => chestFilter = title),
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: region ?? '',
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: teal,
                          ),
                          items: [
                            for (final label in ['', ...a.regions])
                              DropdownMenuItem(
                                value: label,
                                child: Text(
                                  label.isEmpty ? 'Todas las regiones' : label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged:
                              (s) => change(() => region = s == '' ? null : s),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      '${subset.length} cofres',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (subset.isEmpty)
          SliverToBoxAdapter(
            child: empty(
              'No hay cofres con esos filtros',
              'Prueba con otra región o recompensa.',
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(15, 0, 14, 20),
          sliver: SliverList.builder(
            itemCount: subset.length,
            itemBuilder: (_, i) => tile(subset[i]),
          ),
        ),
      ],
    );
  }

  String outfitIcon(Outfit o) => switch (o.source) {
    '014' => 'scarf',
    'Location_Kakariko' || '179' || '177' => 'hood',
    '048' ||
    'Location_Goron' ||
    '171' ||
    '178' ||
    '173' ||
    'Location_Hateno' ||
    'AkkalaLab' => 'helmet',
    '006' || 'Kakariko' || '185' || '175' => 'azure',
    'Location_Rito' => 'feather',
    '115' || '024' || 'Gerudo' => 'circlet',
    '172' || '176' || '180' => 'mask',
    '174' || '005' || '001' => 'forest',
    _ => 'a',
  };
  Widget outfitRow(Outfit o) => ListTile(
    onTap: () => outfit(o),
    contentPadding: const EdgeInsets.only(left: 3),
    leading: imageBadge('a', size: 42),
    title: Text(
      o.name,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
    ),
    subtitle: Text(
      '${o.dlc ? "DLC · " : ""}${o.effect}',
      style: const TextStyle(fontSize: 13, color: muted),
    ),
    trailing: const Icon(Icons.chevron_right_rounded, color: muted),
  );
  void outfit(Outfit o) => sheet((ctx) {
    final items = pieces(o);
    final source = a.index[o.source];
    final extra = switch (o.source) {
      '006' => ['WhiteZora'],
      '046' => ['FaronHatago001'],
      '001' => ['Location_Kakariko', 'Location_Hateno'],
      '115' => ['Gerudo'],
      _ => <String>[],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        headline(
          o.name,
          label: '${o.dlc ? "DLC · " : ""}${o.effect}',
          leading: imageBadge(outfitIcon(o), size: 54),
        ),
        const SizedBox(height: 16),
        eyebrow('Cómo conseguirlo'),
        note(o.note),
        const SizedBox(height: 12),
        if (items.isNotEmpty) ...[
          eyebrow('Piezas en cofres'),
          for (final p in items) tile(p),
        ],
        if (extra.isNotEmpty) ...[
          eyebrow('Otros lugares'),
          for (final id in extra) tile(a.index[id]!, track: false),
        ],
        if (source != null) ...[
          const SizedBox(height: 6),
          FilledButton.icon(
            onPressed: () => locate(source),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Ver ubicación en el mapa'),
          ),
        ],
        if (source != null || extra.isNotEmpty)
          TextButton.icon(
            onPressed: () => mark('outfit-${o.source}'),
            icon: Icon(
              a.done.contains('outfit-${o.source}')
                  ? Icons.check_circle
                  : Icons.circle_outlined,
            ),
            label: Text(
              a.done.contains('outfit-${o.source}')
                  ? 'Conseguido · Deshacer'
                  : 'Marcar atuendo conseguido',
            ),
          ),
      ],
    );
  });
  bool acquired(Outfit o) {
    if (a.index.containsKey(o.source) ||
        ['006', '046', '001', '115'].contains(o.source)) {
      return a.done.contains('outfit-${o.source}');
    }
    return pieces(o).every((p) => a.done.contains(p.id));
  }

  Widget wardrobe() {
    final sets = outfits.where((o) => a.dlc || !o.dlc).toList();
    return ListView.builder(
      key: const PageStorageKey('gear'),
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
      itemCount: sets.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: headline(
              'Atuendos',
              label:
                  '${sets.where(acquired).length} de ${sets.length} conseguidos',
            ),
          );
        }
        final o = sets[i - 1];
        final swatch =
            const [
              Color(0xff3f7162),
              Color(0xff465568),
              Color(0xff984f3b),
              Color(0xff34758a),
              Color(0xff71638a),
              Color(0xff965b35),
            ][(i - 1) % 6];
        return panel(
          InkWell(
            onTap: () => outfit(o),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(11),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [swatch, deep],
                      ),
                    ),
                    child: glyph(outfitIcon(o), 48),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.name, style: serif(17)),
                        const SizedBox(height: 4),
                        Text(
                          '${o.dlc ? "DLC · " : ""}${o.effect}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    acquired(o) ? Icons.check_circle : Icons.chevron_right,
                    color: acquired(o) ? teal : muted,
                  ),
                ],
              ),
            ),
          ),
          padding: EdgeInsets.zero,
        );
      },
    );
  }

  void chapter(Chapter ch) => sheet(
    (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        headline(ch.title, label: ch.tag),
        const SizedBox(height: 14),
        for (final (i, step) in ch.steps.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 29,
                  height: 29,
                  margin: const EdgeInsets.only(top: 6, right: 12),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: deep,
                  ),
                  child: Text('${i + 1}', style: serif(14, color: gold)),
                ),
                Expanded(child: note(step)),
              ],
            ),
          ),
        if (ch.stops.isNotEmpty) ...[
          const SizedBox(height: 15),
          eyebrow('Lugares de la guía'),
          for (final id in ch.stops) tile(a.index[id]!, track: false),
        ],
      ],
    ),
  );
  Widget guide() => ListView(
    padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
    key: const PageStorageKey('book'),
    children: [
      headline('Guía de aventura', label: 'Breath of the Wild'),
      const SizedBox(height: 16),
      for (final (i, ch) in chapters.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(19),
            color: deep,
            child: InkWell(
              onTap: () => chapter(ch),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/map/${["8_12", "13_9", "9_5", "16_7", "10_3", "14_3", "4_12", "9_7"][i]}.webp',
                      fit: BoxFit.cover,
                    ),
                  ),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xff102a33),
                            Color(0xdc102a33),
                            Color(0x50102a33),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 19, 12, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${(i + 1).toString().padLeft(2, "0")}   /   ${ch.tag.toUpperCase()}',
                                style: const TextStyle(
                                  color: gold,
                                  fontSize: 10.5,
                                  letterSpacing: 1.3,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(ch.title, style: serif(19, color: pale)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: pale),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
  Widget progress() {
    final saved =
        a.points
            .where((p) => (showFound ? a.done : a.stars).contains(p.id))
            .toList();
    return ListView.builder(
      key: const PageStorageKey('progress'),
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
      itemCount: saved.length + 1,
      itemBuilder: (_, i) {
        if (i > 0) return tile(saved[i - 1]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            headline('Mi progreso', label: 'Diario de viaje'),
            const SizedBox(height: 16),
            countBar('c', 'Cofres', a.chests.where(a.enabled)),
            countBar('s', 'Santuarios', a.shrines.where(a.enabled)),
            countBar('k', 'Kolog', a.points.where((p) => p.kind == 'k')),
            const SizedBox(height: 6),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Guardados')),
                ButtonSegment(value: true, label: Text('Encontrados')),
              ],
              selected: {showFound},
              onSelectionChanged: (v) => change(() => showFound = v.first),
            ),
            if (saved.isEmpty)
              empty(
                showFound ? 'Sin hallazgos todavía' : 'Sin favoritos todavía',
                showFound
                    ? 'Marca puntos como encontrados desde sus fichas.'
                    : 'Toca el marcador de una ficha para guardarla aquí.',
              ),
          ],
        );
      },
    );
  }
}
