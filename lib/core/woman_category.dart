/// Categorías de "Ver todas" (6 + TODAS = 7 tabs).
///
/// La fuente es el campo `category` de her_echoes.json. Si falta (wildcards
/// o registros nuevos sin el campo), se deduce desde los tags en inglés.
class WomanCategory {
  WomanCategory._();

  /// Orden en que se muestran las tabs.
  static const List<String> all = [
    'science',
    'letters',
    'arts',
    'music',
    'leadership',
    'sport',
  ];

  static const Map<String, String> _labelsEn = {
    'science': 'SCIENCE',
    'letters': 'LITERATURE',
    'arts': 'ARTS',
    'music': 'MUSIC',
    'leadership': 'LEADERSHIP',
    'sport': 'SPORT & ADVENTURE',
  };

  static const Map<String, String> _labelsEs = {
    'science': 'CIENCIA',
    'letters': 'LETRAS',
    'arts': 'ARTES',
    'music': 'MÚSICA',
    'leadership': 'LIDERAZGO',
    'sport': 'DEPORTE Y AVENTURA',
  };

  static String label(String category, bool isEnglish) =>
      (isEnglish ? _labelsEn : _labelsEs)[category] ?? category.toUpperCase();

  static final Map<String, RegExp> _keywords = {
    'music': RegExp(
      r'singer|songwriter|pianist|violin|composer|musician|'
      r'conductor|soprano|opera|cellist|guitar|rapper|vocal|music|'
      r'organist|harpsichord|flaut|drumm|bandlead|bassist',
      caseSensitive: false,
    ),
    'sport': RegExp(
      r'athlet|tennis|swimm|gymnast|footbal|soccer|runner|'
      r'marathon|skier|skater|climb|mountaineer|aviator|pilot|'
      r'explorer|cyclist|golfer|boxer|fencer|olymp|chess|surfer|'
      r'racing|race car|basketball|volleyball|sprinter|jumper|'
      r'judo|wrestl|sail|adventur|traveler|traveller|diver',
      caseSensitive: false,
    ),
    'science': RegExp(
      r'scien|astron|physic|mathemat|chemi|biolog|botan|genetic|'
      r'engineer|comput|inventor|zoolog|geolog|paleont|archaeolog|'
      r'anthropolog|psycholog|psychia|nurse|doctor|surgeon|medic|'
      r'crystallog|virolog|programmer|primatolog|ecolog|'
      r'ornitholog|entomolog|meteorolog|oceanograph|seismolog|'
      r'statistic|logician|toxicolog|cytolog|immunolog|naturalist|'
      r'neuro|pharmac|pathol|epidemi|economist|sociolog|geograph|'
      r'patholog|bacteri|parasit|embryol|physiolog|mycolog|'
      r'conservation|environment|midwi|ethnolog|linguist|'
      r'demograph|spectrosc|microb|mineral|egyptolog|geophys|'
      r'curator|pediatric|obstetric|gyn|cosmolog|geodes|technolog|'
      r'biophys',
      caseSensitive: false,
    ),
    'letters': RegExp(
      r'writer|novelist|poet|author|journalist|playwright|essay|'
      r'editor|philosoph|translator|historian|columnist|critic|'
      r'memoir|diarist|biograph|librar|storytell|publisher|'
      r'screenwriter|report|teacher|educat|literar|humanist|'
      r'scholar|pedagog',
      caseSensitive: false,
    ),
    'leadership': RegExp(
      r'politic|president|prime minister|queen|empress|princess|'
      r'activis|lawyer|judge|jurist|leader|first lady|suffrag|'
      r'diplomat|minister|senator|monarch|duchess|revolution|'
      r'feminist|abolition|entrepreneur|business|philanthrop|'
      r'resistance|reformer|justice|governor|mayor|spy|military|'
      r'soldier|ruler|regent|noble|countess|stateswoman|congress|'
      r'attorney|advocate|unionist|executive|royal|rights|sultan|'
      r'pharaoh|chancellor|founder|tsarina|parliament|humanitarian',
      caseSensitive: false,
    ),
    'arts': RegExp(
      r'actress|actor|paint|danc|sculpt|photogra|film|director|'
      r'artist|model|comed|choreograph|architect|design|illustrat|'
      r'ballet|produc|television|tv |broadcast|host|perform|'
      r'present|entertain|printmak|cinema|fashion|ceram|potter|'
      r'beauty|animator|weaver|vaudev|chef|personality|engraver|'
      r'puppet|muse',
      caseSensitive: false,
    ),
  };

  /// Categoría de una mujer, o null si no se puede deducir
  /// (en ese caso solo aparece en TODAS).
  static String? of(Map<String, dynamic> woman) {
    final explicit = (woman['category'] ?? '').toString().trim();
    if (all.contains(explicit)) return explicit;
    return _fromTag(woman['pro-tag01_en']) ?? _fromTag(woman['pro-tag02_en']);
  }

  /// Gana la palabra clave que aparece primero en el tag.
  static String? _fromTag(dynamic tag) {
    final text = (tag ?? '').toString();
    String? best;
    var bestStart = text.length;
    _keywords.forEach((category, pattern) {
      final match = pattern.firstMatch(text);
      if (match != null && match.start < bestStart) {
        best = category;
        bestStart = match.start;
      }
    });
    return best;
  }
}
