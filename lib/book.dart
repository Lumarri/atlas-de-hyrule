class Outfit {
  const Outfit(
    this.name,
    this.effect,
    this.note,
    this.source, {
    this.dlc = false,
  });
  final String name, effect, note, source;
  final bool dlc;
}

// A numeric source matches equipment in chests. Other sources are map references.
const outfits = [
  Outfit(
    'Trepador',
    'Escalada rápida',
    'Hay una pieza en cada uno de tres santuarios. Abre los cofres antes de llegar al altar. Con las tres piezas a nivel 2 gastarás menos vigor al saltar mientras escalas.',
    '014',
  ),
  Outfit(
    'Sigilo sheikah',
    'Menos ruido',
    'En la tienda de Kakariko compra la máscara (500 rupias), la camiseta (700) y las mallas (600). Con las tres piezas a nivel 2 correrás más rápido de noche.',
    'Location_Kakariko',
  ),
  Outfit(
    'Bárbaro',
    'Ataque aumentado',
    'Resuelve los tres laberintos de Hyrule. Cada santuario del centro contiene una pieza. El conjunto completo a nivel 2 reduce el consumo de vigor en ataques cargados.',
    '048',
  ),
  Outfit(
    'Zora',
    'Natación rápida',
    'El rey Dorphan te entrega la armadura en la misión de Vah Ruta. Para el casco, usa Imán en el lago Toto. Las grebas son la recompensa de la misión de la foto del centaleón en la región zora.',
    '006',
  ),
  Outfit(
    'Orni',
    'Resistencia al frío',
    'Compra la pluma (1000), la túnica (600) y el pantalón (550) en el poblado orni. Dos niveles de protección bastan para las zonas más frías.',
    'Location_Rito',
  ),
  Outfit(
    'Ignífugo',
    'Protección volcánica',
    'Compra el casco (2000), la armadura (600) y las botas (700) en Ciudad Goron. Puedes conseguir la armadura a cambio de 10 lagartos ignífugos en la mina meridional.',
    'Location_Goron',
  ),
  Outfit(
    'Gerudo',
    'Disfraz para la ciudadela',
    'Habla con el mercader de la azotea del bazar Sekken tras investigar el acceso a la ciudadela. Lleva 600 rupias. Ponte las tres piezas para pasar la entrada.',
    'Oasis',
  ),
  Outfit(
    'Desierto',
    'Resistencia al calor',
    'El club secreto de la ciudadela vende la hombrera, el coletero y el pantalón. Escucha la conversación del bar desde la ventana de la casa contigua para conocer la contraseña.',
    'Gerudo',
  ),
  Outfit(
    'Luminoso',
    'Camuflaje ante esqueletos',
    'Entra en el club secreto de la ciudadela Gerudo. Para las tres piezas necesitas 2400 rupias y 9 gemas luminosas. Mejora todo el conjunto dos veces para activar la bonificación.',
    'Gerudo',
  ),
  Outfit(
    'Aislante',
    'Resistencia eléctrica',
    'Consigue el pantalón y la túnica en los santuarios indicados. Para el casco, quita el objeto metálico del techo de la posta del lago y vuelve a hablar con la encargada.',
    '046',
  ),
  Outfit(
    'Hyliano',
    'Protección básica',
    'Venden capucha, túnica y pantalón en Kakariko y Hatelia. También puedes sacar el pantalón del cofre de las ruinas del Templo del Tiempo.',
    '001',
  ),
  Outfit(
    'Soldado',
    'Defensa elevada',
    'Ve a la tienda de Hatelia. El casco cuesta 180 rupias, la armadura 250 y las grebas 200. Es una buena opción cuando te interesa la defensa.',
    'Location_Hateno',
  ),
  Outfit(
    'Túnica del elegido',
    'Muestra la salud de enemigos',
    'Desbloquea la cámara y visita uno de los lugares de las fotos de la piedra sheikah. Después de recuperar el recuerdo, vuelve a hablar con Impa en Kakariko.',
    'Kakariko',
  ),
  Outfit(
    'Ancestral',
    'Protección ancestral',
    'Activa el horno del laboratorio de Akkala. Lleva al robot 2000 rupias por pieza, engranajes, núcleos y otras partes de guardián. Mejora el conjunto al nivel 2 para potenciar el equipo ancestral.',
    'AkkalaLab',
  ),
  Outfit(
    'De lo salvaje',
    'Recompensa de santuarios',
    'Completa los 120 santuarios del juego base. Regresa al Templo olvidado y abre los tres cofres junto a la estatua de la diosa.',
    '005',
  ),
  Outfit(
    'Casaca forrada',
    'Resistencia al frío',
    'Entrega al anciano su receta de carne, lubina y baya ígnea, o llega a la cima del monte Hylia. Si ya tienes la paravela y te falta la prenda, mira en su cabaña.',
    '044',
  ),
  Outfit(
    'Ropa vieja',
    'Primeras prendas',
    'Los dos cofres de la entrada del santuario de la vida contienen la camisa y el pantalón.',
    '043',
  ),
  Outfit(
    'Diadema de diamante',
    'Protección ancestral',
    'Busca la cámara bajo el laberinto de la isla de Akkala. El cofre está rodeado de guardianes. También se vende en la joyería gerudo tras ayudar a su dueña.',
    '024',
  ),
  Outfit(
    'Casco del trueno',
    'Protección contra los rayos',
    'Recupera el casco en la guarida del clan Yiga. Para que Riju te lo preste, vuelve a la ciudadela después de Vah Naboris y resuelve los problemas de sus habitantes.',
    '115',
  ),
  Outfit(
    'Buceador',
    'Natación rápida',
    'La misión de Xenoblade Chronicles 2 añade tres estrellas rojas. De noche mira al sur desde el puente de Hylia, al este desde la calavera de Akkala y al sureste desde la cima de Hebra. Sigue cada estrella hasta su cofre.',
    '185',
  ),
  Outfit(
    'Máscara de Majora',
    'Camuflaje',
    'En las ruinas del cuartel cerca del lago de Komolo, usa Imán para sacar el cofre EX semienterrado. La máscara confunde a varios tipos de enemigos.',
    '172',
    dlc: true,
  ),
  Outfit(
    'Guardia real',
    'Uniforme del castillo',
    'Busca los cofres EX en el comedor y sus pasillos, la sala de la guardia y la zona superior del bastión central. Usa Imán para localizar los cofres bajo los escombros.',
    '179',
    dlc: true,
  ),
  Outfit(
    'Espectro',
    'Ataque aumentado',
    'Revisa las ruinas del coliseo, del altar ceremonial y de la guarnición de Hyrule. Activa Imán y examina las bases de los muros.',
    '171',
    dlc: true,
  ),
  Outfit(
    'Máscara de kolog',
    'Detecta semillas',
    'En el Bosque Perdido sigue las antorchas. Examina con Imán los troncos huecos. La máscara se agita si hay un kolog cerca.',
    '176',
    dlc: true,
  ),
  Outfit(
    'Tingle',
    'Rapidez nocturna',
    'Busca los tres cofres EX de la llanura de Hyrule. Revisa las ruinas del mercado, la cárcel y la aldea, junto a los muros caídos.',
    '174',
    dlc: true,
  ),
  Outfit(
    'Ganon fantasma',
    'Sigilo',
    'Busca bajo la cascada del lago de Faroria, cerca del puente de Sarjón y junto a las estatuas de piedra del bosque de Farone. Usa Imán.',
    '180',
    dlc: true,
  ),
  Outfit(
    'Casco de Midna',
    'Protección ancestral',
    'En las ruinas del templo de los sabios usa Imán entre los restos de piedra y el agua.',
    '173',
    dlc: true,
  ),
  Outfit(
    'Casco de Zant',
    'Evita la congelación',
    'Busca en el pequeño pantano del interior de la selva de Farone. El cofre EX está entre árboles.',
    '178',
    dlc: true,
  ),
  Outfit(
    'Capucha de Ravio',
    'Escalada lateral rápida',
    'Busca en la fuente con forma de dragón del lago Drako, cerca del manantial del valor. Activa Imán.',
    '177',
    dlc: true,
  ),
  Outfit(
    'Camiseta de langosta',
    'Resistencia al calor',
    'Usa Imán en el agua del nacimiento del río Hylia, al sur del lago.',
    '175',
    dlc: true,
  ),
  Outfit(
    'Nintendo Switch',
    'Camiseta especial',
    'Examina el muro exterior cerca del santuario de Ja Baij en la meseta.',
    '170',
    dlc: true,
  ),
];

class Chapter {
  const Chapter(this.title, this.tag, this.stops, this.steps);
  final String title, tag;
  final List<String> stops, steps;
}

const chapters = [
  Chapter(
    'De la meseta a la paravela',
    'Primeros pasos',
    ['Tower07', 'Dungeon038', 'Dungeon041', 'Dungeon009', 'Dungeon065'],
    [
      'Al salir del santuario de la vida, sigue la señal de la piedra sheikah. Activa la torre y marca los cuatro santuarios naranjas desde lo alto.',
      'En Oman Au, usa Imán para retirar las placas del suelo y tender un puente. En Ja Baij, utiliza las dos formas de bomba para abrirte camino.',
      'En Owa Daim, paraliza el mecanismo para cruzar la plataforma. En Keh Namut, crea pilares de hielo bajo las puertas y sobre el agua. Cocina bayas ígneas antes de subir al frío.',
      'Canjea los cuatro símbolos de valía en la estatua del Templo del Tiempo. Sube al tejado y habla con el anciano para conseguir la paravela.',
    ],
  ),
  Chapter(
    'El camino a Kakariko',
    'Historia principal',
    ['Tower08', 'FaronHatago000', 'Kakariko', 'Hateno'],
    [
      'Cruza el paso entre los Picos Gemelos y busca la posta al este. Sigue el camino hacia el norte, cruza el puente y sube hacia Kakariko.',
      'Ayuda a Obab a recuperar sus maracas junto al camino. A partir de entonces podrás canjear semillas kolog por espacio de inventario.',
      'Habla con Impa y ve al laboratorio de Hatelia. Lleva la llama azul con una antorcha, encendiendo faroles por el camino, para activar el horno y recuperar la cámara.',
    ],
  ),
  Chapter(
    'Cofres ocultos y sensor',
    'Exploración',
    ['Hateno', 'HyruleCastle'],
    [
      'En el laboratorio de Hatelia mejora el sensor con tres tornillos ancestrales. Fotografía un cofre para registrarlo en la enciclopedia y selecciónalo como objetivo del sensor.',
      'Activa Imán cerca del agua y en las ruinas para distinguir cofres metálicos enterrados. Si uno de madera flota, crea un bloque de hielo debajo.',
      'En un santuario, el pequeño símbolo de cofre junto a su nombre en el mapa del juego indica que ya has recogido todos sus cofres. En este atlas puedes marcar cada uno por separado.',
    ],
  ),
  Chapter(
    'Las cuatro bestias divinas',
    'Historia principal',
    ['WhiteZora', 'Goron', 'Rito', 'Gerudo'],
    [
      'Puedes elegir el orden. Para Vah Ruta, empieza en la región de los zora. Consigue la armadura zora y reúne 20 flechas eléctricas antes de volver con Sidon.',
      'Para Vah Rudania, prepara elixires ignífugos en la posta de la montaña. En Ciudad Goron habla con el jefe y busca a Yunobo en la mina.',
      'Para Vah Medoh, equipa dos niveles de protección contra el frío. Habla con el patriarca orni y completa la prueba de Teba en la zona de entrenamiento.',
      'Para Vah Naboris, consigue el disfraz en el bazar Sekken y habla con Riju. Recupera el casco del trueno en la guarida Yiga. En la aproximación mantente dentro del círculo de protección.',
    ],
  ),
  Chapter(
    'El Bosque Perdido',
    'Espada Maestra',
    ['Tower05', 'Cokiri'],
    [
      'Entra por el camino al noreste de la torre del bosque. Sigue las antorchas encendidas hasta que encuentres dos juntas.',
      'Enciende una antorcha y detente para observar hacia dónde viajan las chispas. Avanza unos pasos en esa dirección y vuelve a comprobarla. Retrocede si se cierra la niebla.',
      'Para sacar la Espada Maestra del pedestal necesitas 13 corazones permanentes. Los amarillos de la comida no cuentan.',
    ],
  ),
  Chapter(
    'Cocina y clima',
    'Supervivencia',
    ['Rito', 'Goron', 'Oasis'],
    [
      'Para el frío, cocina bayas ígneas. Para el calor del desierto, prueba con sandía gélida. Una misma comida solo puede conservar un tipo de efecto especial.',
      'El calor volcánico requiere protección ignífuga. Combina un lagarto ignífugo y una parte de monstruo en una cacerola para preparar un elixir.',
      'Cocina un rábano vivaz por separado para recuperar toda la salud y añadir corazones temporales. Guarda platos de vigor para las escaladas largas.',
    ],
  ),
  Chapter(
    'Mejoras de las grandes hadas',
    'Atuendos',
    ['Kakariko', 'Tower02', 'Tower11', 'Tower04'],
    [
      'La primera fuente fácil de encontrar está en el bosque cuesta arriba desde el santuario de Kakariko. Busca otras en Tabanta, cerca del lago de Akkala y al suroeste del desierto gerudo.',
      'Las fuentes cuestan 100, 500, 1000 y 10 000 rupias en el orden en que las abras. Cada fuente aumenta el nivel máximo de mejora disponible en todas.',
      'Reúne los materiales indicados por el hada. En varios conjuntos, mejorar todas las piezas dos veces y llevarlas juntas activa un efecto adicional.',
    ],
  ),
  Chapter('Cómo leer el atlas', 'Ayuda', [], [
    'Pellizca el mapa o toca + y −. Toca dos veces para acercar una zona. La brújula muestra el mapa completo y la mira vuelve a Hyrule central.',
    'En áreas densas se agrupan los puntos. Toca el número para separarlos o ver la lista. Los cofres interiores se sitúan en la entrada del santuario. La cuadrícula A–J y 1–8 divide la superficie de oeste a este y de norte a sur.',
    'Activa semillas, torres o modo experto desde los filtros. El progreso y los favoritos se guardan en este dispositivo. Algunas recompensas pueden variar con tu avance en el juego.',
    'Guía de aficionados sin afiliación con Nintendo. Datos de posiciones y cartografía de BotW Object Map de ZeldaMods (objmap.zeldamods.org). Nombres de santuario de la versión americana. The Legend of Zelda y sus elementos pertenecen a Nintendo.',
  ]),
];
