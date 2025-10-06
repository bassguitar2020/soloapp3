import 'dart:convert';

// Models for the list view returned by the PokeAPI /pokemon endpoint.
class PokemonListResponse {
  final int count;
  final String? next;
  final List<PokemonListItem> results;

  PokemonListResponse({required this.count, this.next, required this.results});

  factory PokemonListResponse.fromJson(Map<String, dynamic> json) {
    // Defensive parsing keeps the list usable even if the API omits fields.
    final List<dynamic> raw = json['results'] ?? [];
    return PokemonListResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      results: raw.map((e) => PokemonListItem.fromJson(e)).toList(),
    );
  }
}

// Individual entry referenced in the list payload (name, id, and sprite).
class PokemonListItem {
  final String name;
  final String url;
  final int id;
  final String imageUrl;

  PokemonListItem({
    required this.name,
    required this.url,
    required this.id,
    required this.imageUrl,
  });

  factory PokemonListItem.fromJson(Map<String, dynamic> json) {
    final url = json['url'] as String;
    // URL ends with ".../pokemon/<id>/" — extract <id>
    final idStr = url.split('/').where((s) => s.isNotEmpty).last;
    final id = int.tryParse(idStr) ?? 0;
    final imageUrl =
        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';

    return PokemonListItem(
      name: (json['name'] as String?)?.toUpperCase() ?? 'UNKNOWN',
      url: url,
      id: id,
      imageUrl: imageUrl,
    );
  }
}

// Detailed Pokémon data used by the detail screen.
class PokemonDetail {
  final int id;
  final String name;
  final int height;
  final int weight;
  final List<String> types;
  final String spriteUrl;

  PokemonDetail({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    required this.spriteUrl,
  });

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    final typesRaw = (json['types'] as List<dynamic>? ?? []);
    final types = typesRaw
        .map((e) => (e['type']?['name'] as String?) ?? '')
        .where((s) => s.isNotEmpty)
        .map((s) => s.toUpperCase())
        .toList();

    return PokemonDetail(
      id: json['id'] ?? 0,
      name: (json['name'] as String? ?? 'unknown').toUpperCase(),
      height: json['height'] ?? 0,
      weight: json['weight'] ?? 0,
      types: types,
      spriteUrl: json['sprites']?['front_default'] ??
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/0.png',
    );
  }

  static PokemonDetail fromBytes(List<int> bytes) =>
      PokemonDetail.fromJson(jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>);
}
