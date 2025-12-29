import 'package:hive/hive.dart';

abstract class PokedexLocalDataSource {
  List<Map<String, Object?>>? getPokemonPage(int offset, int limit);
  Future<void> savePokemonPage(
    int offset,
    int limit,
    List<Map<String, Object?>> pokemonList,
  );

  Map<String, Object?>? getPokemonDetail(int id);
  Future<void> savePokemonDetail(int id, Map<String, Object?> detail);

  Future<void> clearCache();
}

class PokedexLocalDataSourceImpl implements PokedexLocalDataSource {
  static const String _pokemonListBoxName = 'pokemon_list_cache';
  static const String _pokemonDetailBoxName = 'pokemon_detail_cache';

  final Box<List<Object?>> _listBox;
  final Box<Map<Object?, Object?>> _detailBox;

  PokedexLocalDataSourceImpl({
    required Box<List<Object?>> listBox,
    required Box<Map<Object?, Object?>> detailBox,
  })  : _listBox = listBox,
        _detailBox = detailBox;

  static Future<PokedexLocalDataSourceImpl> create() async {
    final listBox = await Hive.openBox<List<Object?>>(_pokemonListBoxName);
    final detailBox =
        await Hive.openBox<Map<Object?, Object?>>(_pokemonDetailBoxName);
    return PokedexLocalDataSourceImpl(listBox: listBox, detailBox: detailBox);
  }

  String _buildListKey(int offset, int limit) => 'page_${offset}_$limit';

  String _buildDetailKey(int id) => 'pokemon_$id';

  @override
  List<Map<String, Object?>>? getPokemonPage(int offset, int limit) {
    final key = _buildListKey(offset, limit);
    final cached = _listBox.get(key);

    if (cached == null) return null;

    return cached
        .map((item) => _convertToStringKeyMap(item as Map<Object?, Object?>))
        .toList();
  }

  @override
  Future<void> savePokemonPage(
    int offset,
    int limit,
    List<Map<String, Object?>> pokemonList,
  ) async {
    final key = _buildListKey(offset, limit);
    await _listBox.put(key, pokemonList);
  }

  @override
  Map<String, Object?>? getPokemonDetail(int id) {
    final key = _buildDetailKey(id);
    final cached = _detailBox.get(key);

    if (cached == null) return null;

    return _convertToStringKeyMap(cached);
  }

  @override
  Future<void> savePokemonDetail(int id, Map<String, Object?> detail) async {
    final key = _buildDetailKey(id);
    await _detailBox.put(key, detail);
  }

  @override
  Future<void> clearCache() async {
    await _listBox.clear();
    await _detailBox.clear();
  }

  Map<String, Object?> _convertToStringKeyMap(Map<Object?, Object?> map) {
    return map.map((key, value) {
      final stringKey = key.toString();
      if (value is Map<Object?, Object?>) {
        return MapEntry(stringKey, _convertToStringKeyMap(value));
      } else if (value is List) {
        return MapEntry(stringKey, _convertList(value));
      }
      return MapEntry(stringKey, value);
    });
  }

  List<Object?> _convertList(List<Object?> list) {
    return list.map((item) {
      if (item is Map<Object?, Object?>) {
        return _convertToStringKeyMap(item);
      } else if (item is List) {
        return _convertList(item);
      }
      return item;
    }).toList();
  }
}

