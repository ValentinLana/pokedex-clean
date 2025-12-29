import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../../core/errors/exceptions.dart';
import '../../models/pokemon_detail_model.dart';
import '../../models/pokemon_list_response_model.dart';

abstract class PokedexRemoteDataSource {
  Future<PokemonListResponseModel> getPokemonPage(int offset, int limit);
  Future<PokemonDetailModel> getPokemonDetail(int id);
}

class PokedexRemoteDataSourceImpl implements PokedexRemoteDataSource {
  final Dio _dio;

  static const String _baseUrl = 'https://pokeapi.co/api/v2/';

  // ANSI color codes
  static const String _cyan = '\x1B[36m';
  static const String _green = '\x1B[32m';
  static const String _red = '\x1B[31m';
  static const String _yellow = '\x1B[33m';
  static const String _reset = '\x1B[0m';
  static const String _bold = '\x1B[1m';

  PokedexRemoteDataSourceImpl(this._dio);

  @override
  Future<PokemonListResponseModel> getPokemonPage(int offset, int limit) async {
    final url = '${_baseUrl}pokemon?offset=$offset&limit=$limit';
    debugPrint('$_cyan$_bold══════════════════════════════════════════$_reset');
    debugPrint('$_cyan$_bold🌐 [API REQUEST] GET $url$_reset');
    debugPrint('$_cyan$_bold══════════════════════════════════════════$_reset');
    final stopwatch = Stopwatch()..start();

    try {
      final response = await _dio.get<Map<String, Object?>>(
        '${_baseUrl}pokemon',
        queryParameters: {
          'offset': offset,
          'limit': limit,
        },
      );

      stopwatch.stop();
      debugPrint('$_green$_bold✅ [API SUCCESS] pokemon list - ${stopwatch.elapsedMilliseconds}ms$_reset');

      return PokemonListResponseModel.fromJson(response.data!);
    } on DioException catch (e) {
      stopwatch.stop();
      debugPrint('$_red$_bold❌ [API ERROR] pokemon list - ${stopwatch.elapsedMilliseconds}ms - ${e.message}$_reset');
      throw _handleDioException(e);
    }
  }

  @override
  Future<PokemonDetailModel> getPokemonDetail(int id) async {
    final url = '${_baseUrl}pokemon/$id';
    debugPrint('$_yellow$_bold══════════════════════════════════════════$_reset');
    debugPrint('$_yellow$_bold🌐 [API REQUEST] GET $url$_reset');
    debugPrint('$_yellow$_bold══════════════════════════════════════════$_reset');
    final stopwatch = Stopwatch()..start();

    try {
      final response = await _dio.get<Map<String, Object?>>(url);

      stopwatch.stop();
      debugPrint('$_green$_bold✅ [API SUCCESS] pokemon #$id - ${stopwatch.elapsedMilliseconds}ms$_reset');

      return PokemonDetailModel.fromJson(response.data!);
    } on DioException catch (e) {
      stopwatch.stop();
      debugPrint('$_red$_bold❌ [API ERROR] pokemon #$id - ${stopwatch.elapsedMilliseconds}ms - ${e.message}$_reset');
      throw _handleDioException(e);
    }
  }

  Exception _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(message: 'Connection timeout');
      case DioExceptionType.connectionError:
        return const NetworkException(message: 'No internet connection');
      case DioExceptionType.badResponse:
        return ServerException(
          message: e.response?.statusMessage ?? 'Server error',
          statusCode: e.response?.statusCode,
        );
      case DioExceptionType.cancel:
        return const NetworkException(message: 'Request cancelled');
      case DioExceptionType.badCertificate:
        return const NetworkException(message: 'Invalid certificate');
      case DioExceptionType.unknown:
        return NetworkException(message: e.message ?? 'Unknown error');
    }
  }
}
