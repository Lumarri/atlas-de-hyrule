part of 'main.dart';

extension _Details on _HomeState {
  void settings() => sheet(
    (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        headline(
          'Filtros del mapa',
          trailing: IconButton(
            tooltip: 'Cerrar',
            onPressed: () => Navigator.pop(ctx),
            icon: const Icon(Icons.close),
          ),
        ),
        const SizedBox(height: 12),
        eyebrow('Puntos de interés'),
        Wrap(
          spacing: 7,
          runSpacing: 6,
          children: [
            for (final key in layerNames.keys)
              FilterChip(
                avatar: glyph(key, 23),
                selected: a.layers.contains(key),
                showCheckmark: false,
                selectedColor: deep,
                label: Text(
                  layerNames[key]!,
                  style: TextStyle(
                    color: a.layers.contains(key) ? pale : deep,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                onSelected: (_) => layer(key),
              ),
          ],
        ),
        const SizedBox(height: 12),
        for (final row in <(String, bool, ValueChanged<bool>)>[
          ('Nombres de lugares', a.labels, (v) => a.labels = v),
          ('Ocultar encontrados en el mapa', a.hide, (v) => a.hide = v),
          ('Contenido descargable (DLC)', a.dlc, (v) => a.dlc = v),
          ('Cofres del modo experto', a.master, (v) => a.master = v),
        ])
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              row.$1,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            value: row.$2,
            onChanged:
                (v) => change(() {
                  row.$3(v);
                  mapKey.currentState?.clear();
                }, save: true),
          ),
        const SizedBox(height: 4),
        note(
          'La lista de cofres y el progreso respetan los filtros de DLC y modo experto.',
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Listo'),
          ),
        ),
      ],
    ),
  );
  Widget field(
    String hint,
    ValueChanged<String> input, {
    TextEditingController? controller,
    bool auto = false,
  }) {
    return TextField(
      controller: controller,
      autofocus: auto,
      onChanged: input,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: muted, fontSize: 14),
        prefixIcon: const Icon(Icons.search_rounded, color: teal),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        suffixIcon:
            controller != null && controller.text.isNotEmpty
                ? IconButton(
                  tooltip: 'Borrar',
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    controller.clear();
                    input('');
                  },
                )
                : null,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: border),
          borderRadius: BorderRadius.circular(16),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: teal),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  void search() {
    String query = '';
    sheet((ctx) {
      final key = simple(query);
      final sets =
          outfits
              .where(
                (v) =>
                    (a.dlc || !v.dlc) &&
                    key.isNotEmpty &&
                    simple('${v.name} ${v.effect}').contains(key),
              )
              .toList();
      final results =
          key.isEmpty
              ? [
                'HyruleCastle',
                'Kakariko',
                'Cokiri',
                'Gerudo',
                'WhiteZora',
                'Hateno',
                'Rito',
                'Goron',
              ].map((id) => a.index[id]!).toList()
              : a.points
                  .where(
                    (p) => a.enabled(p) && a.searchText[p.id]!.contains(key),
                  )
                  .toList();
      if (key.isNotEmpty) {
        int score(Point p) => simple(p.title).contains(key) ? 0 : 1;
        results.sort((x, y) => score(x).compareTo(score(y)));
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: field(
                    'Buscar objeto, lugar o región…',
                    (v) => change(() => query = v),
                    auto: true,
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar búsqueda',
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 14),
            eyebrow(
              key.isEmpty
                  ? 'Lugares destacados'
                  : '${results.length + sets.length} resultados',
            ),
            Expanded(
              child:
                  results.isEmpty && sets.isEmpty
                      ? SingleChildScrollView(
                        child: empty(
                          'Sin resultados',
                          'Prueba otro nombre o revisa los filtros de contenido.',
                        ),
                      )
                      : ListView.builder(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: results.length + sets.length,
                        itemBuilder:
                            (_, i) =>
                                i < sets.length
                                    ? outfitRow(sets[i])
                                    : tile(
                                      results[i - sets.length],
                                      track: false,
                                    ),
                      ),
            ),
          ],
        ),
      );
    }, fraction: .9);
  }

  void group(List<Point> points) => sheet(
    (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        headline('En esta zona', label: '${points.length} puntos'),
        const SizedBox(height: 12),
        for (final p in points) tile(p),
      ],
    ),
  );
  String hint(Point p) {
    if (p.key == 'Weapon_Shield_030') {
      return 'Baja a los calabozos del castillo y supera el encuentro con el hinox esquelético para que aparezca el cofre.';
    }
    if (p.row['trial'] == true) {
      return 'Este cofre aparece durante la primera prueba de la Balada de los Elegidos.';
    }
    if (p.shrine.isNotEmpty) {
      return 'Está dentro del santuario de ${a.index[p.shrine]!.name}. El mapa indica la entrada. Comprueba el símbolo de cofre junto al nombre del santuario en el juego para saber si te queda alguno.';
    }
    if (p.kind == 'k') {
      return 'Examina este punto en busca de piedras fuera de lugar, círculos incompletos, flores o destellos. Sigue la pista y resuelve el acertijo para recibir la semilla.';
    }
    if (p.kind == 's') {
      final number = int.parse(p.id.substring(7));
      if (number == 38) {
        return 'Usa Imán para levantar las placas y acceder al pasadizo. Alterna las plataformas metálicas para cruzar la sala.';
      }
      if (number == 41) {
        return 'Usa las bombas para abrir los muros. Prueba la bomba redonda en los conductos y la cuadrada sobre las plataformas.';
      }
      if (number == 65) {
        return 'Forma pilares de hielo en el agua para subir, levantar la puerta y mover la plataforma.';
      }
      if (number == 9) {
        return 'Paraliza el mecanismo para cruzar y congela el movimiento de la roca en la pendiente.';
      }
      if (number == 17 || number == 44) {
        return 'Los dos santuarios de los Picos Gemelos se resuelven en pareja. Fotografía la posición inicial de las esferas y copia esa disposición en el santuario de la otra cima.';
      }
      if (number == 22) {
        return 'Cuenta cuántas veces se repite cada constelación en el mural del fondo. Coloca la esfera de cada columna en la fila que corresponde al número de apariciones.';
      }
      if (number == 99) {
        return 'Sigue las indicaciones del instructor. Practica la esquiva y la guardia perfecta antes de avanzar al altar.';
      }
      if (number >= 70 && number < 90) {
        return 'Prueba de fuerza ${number < 76
            ? "básica"
            : number < 82
            ? "media"
            : "avanzada"}. Aprovecha los obstáculos de la sala para interrumpir las cargas del miniguardián. Revisa el cofre antes del altar.';
      }
      if (number >= 90 && number < 120) {
        return 'Santuario de bendición. La prueba consiste en encontrar o desbloquear el acceso. Recoge el tesoro del interior antes de ir al altar.';
      }
      return p.dlc
          ? 'Forma parte de la Balada de los Elegidos. Completa las cuatro bestias divinas y regresa al santuario de la vida para empezar.'
          : 'Activa el terminal de la entrada para desbloquear el viaje rápido. Examina los laterales y las plataformas elevadas antes de llegar al altar.';
    }
    if (p.kind == 't') {
      return 'Sube hasta la plataforma superior y activa el terminal para revelar el mapa de la región. Aprovecha la altura para marcar los santuarios cercanos.';
    }
    if (p.kind == 'l') {
      return 'Usa este lugar como referencia de viaje. Abajo encontrarás algunos de los puntos de interés más cercanos.';
    }
    if (p.kind == 'a') {
      return 'Visita esta tienda de ropa y habla con el vendedor. En Atuendos puedes consultar los efectos de cada conjunto.';
    }
    return switch (p.row['box']) {
      'Enemy' =>
        'Revisa el campamento y derrota al grupo que lo protege para desbloquear el cofre.',
      'Wood' =>
        'Si flota en el agua, prueba a levantarlo creando una columna de hielo justo debajo.',
      'Iron' =>
        'Activa Imán para localizarlo. Si está bajo el agua o semienterrado, usa el módulo para extraerlo.',
      _ =>
        'Comprueba también la altura del terreno. En las ruinas, revisa los pisos superiores y las cámaras inferiores.',
    };
  }

  List<Point> pieces(Outfit o) =>
      a.chests.where((p) => p.key.contains('Armor_${o.source}_')).toList();
  void details(Point p) => sheet((ctx) {
    final set =
        p.gear
            ? outfits
                .where((o) => p.key.contains('Armor_${o.source}_'))
                .firstOrNull
            : null;
    final found = a.done.contains(p.id);
    final loot = a.inside[p.id] ?? [];
    final nearby =
        p.kind == 'l' || p.kind == 't'
            ? (a.points
                    .where(
                      (q) =>
                          q != p &&
                          'sc'.contains(q.kind) &&
                          q.shrine.isEmpty &&
                          a.enabled(q),
                    )
                    .toList()
                  ..sort(
                    (x, y) => (x.xy - p.xy).distanceSquared.compareTo(
                      (y.xy - p.xy).distanceSquared,
                    ),
                  ))
                .take(4)
            : <Point>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        headline(
          p.title,
          label:
              '${p.type}${p.dlc
                  ? " · DLC"
                  : p.master
                  ? " · Experto"
                  : ""}',
          leading: imageBadge(p.gear ? 'a' : p.kind, size: 52),
          trailing: bookmark(p.id),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 118,
            child: GestureDetector(
              onTap: () => locate(p),
              child: LayoutBuilder(
                builder: (_, b) {
                  final width = math.max(2300.0, b.maxWidth * 2);
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        width: width,
                        height: width * .8,
                        left: (b.maxWidth / 2 - width * (.5 + p.xy.dx / 10240))
                            .clamp(b.maxWidth - width, 0),
                        top: (59 - width * (.4 + p.xy.dy / 10240)).clamp(
                          118 - width * .8,
                          0,
                        ),
                        child: Image.asset(
                          'assets/map/base.webp',
                          fit: BoxFit.fill,
                        ),
                      ),
                      Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(
                          color: deep,
                          shape: BoxShape.circle,
                          border: Border.all(color: gold, width: 2),
                          boxShadow: shadow,
                        ),
                        child: Center(child: glyph(p.gear ? 'a' : p.kind, 32)),
                      ),
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: deep,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p.grid,
                            style: const TextStyle(
                              color: pale,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(p.region, style: serif(18)),
        if (p.row['loc'] != null)
          Text(
            'Castillo de Hyrule · ${p.row["loc"]}',
            style: const TextStyle(color: teal, fontWeight: FontWeight.bold),
          ),
        note('${a.directions(p)} ${hint(p)}'),
        if (p.shrine.isEmpty && p.kind == 'c')
          Text(
            'Altitud aprox. ${p.height} m  ·  X ${p.xy.dx.round()}  Z ${p.xy.dy.round()}',
            style: const TextStyle(color: muted, fontSize: 13),
          ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => locate(p),
          icon: const Icon(Icons.map_outlined),
          label: const Text('Ver en el mapa'),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: () => mark(p.id),
          icon: Icon(found ? Icons.check_circle : Icons.circle_outlined),
          label: Text(
            found ? 'Encontrado · Deshacer' : 'Marcar como encontrado',
          ),
        ),
        if (set != null) outfitRow(set),
        if (p.shrine.isNotEmpty) tile(a.index[p.shrine]!, track: false),
        if (loot.isNotEmpty) ...[
          eyebrow('Cofres del santuario · ${loot.length}'),
          for (final q in loot) tile(q),
        ],
        if (nearby.isNotEmpty) ...[
          eyebrow('Cerca de aquí'),
          for (final q in nearby) tile(q),
        ],
      ],
    );
  });
}
