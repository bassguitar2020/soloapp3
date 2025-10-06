import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon_model.dart';

class PokeApiService {
  // Root URL for all PokeAPI requests issued.
  static const _base = 'https://pokeapi.co/api/v2';

  Future<PokemonListResponse> fetchPokemonList({int offset = 0, int limit = 30}) async {
    // Paginated list endpoint; callers vary offset/limit to page through results.
    final uri = Uri.parse('$_base/pokemon?offset=$offset&limit=$limit');
    final res = await http.get(uri);

    if (res.statusCode == 200) {
      return PokemonListResponse.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to load list (HTTP ${res.statusCode})');
  }

  Future<PokemonDetail> fetchPokemonByNameOrId(String query) async {
    final cleaned = query.trim().toLowerCase();
    if (cleaned.isEmpty) {
      throw Exception('Please enter a Pokémon name or ID.');
    }
    // Detail endpoint accepts either a numeric ID or a case-insensitive name.
    final uri = Uri.parse('$_base/pokemon/$cleaned');
    final res = await http.get(uri);

    if (res.statusCode == 200) {
      return PokemonDetail.fromBytes(res.bodyBytes);
    }
    if (res.statusCode == 404) {
      throw Exception('No Pokémon found for "$query".');
    }
    throw Exception('Failed to load Pokémon (HTTP ${res.statusCode}).');
  }
}
