import 'package:dio/dio.dart';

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

  PokedexRemoteDataSourceImpl(this._dio);

  @override
  Future<PokemonListResponseModel> getPokemonPage(int offset, int limit) async {
    try {
      final response = await _dio.get<Map<String, Object?>>(
        '${_baseUrl}pokemon',
        queryParameters: {
          'offset': offset,
          'limit': limit,
        },
      );

      return PokemonListResponseModel.fromJson(response.data!);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  @override
  Future<PokemonDetailModel> getPokemonDetail(int id) async {
    try {
      final response = await _dio.get<Map<String, Object?>>(
        '${_baseUrl}pokemon/$id',
      );

      return PokemonDetailModel.fromJson(response.data!);
    } on DioException catch (e) {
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

