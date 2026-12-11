
import 'package:dio/dio.dart';

class MedicineApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.fda.gov',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  Future<List<Map<String, dynamic>>> searchMedicines(
    String query,
  ) async {
    try {
      final response = await _dio.get(
        '/drug/label.json',
        queryParameters: {
          'search':
              'openfda.brand_name:"$query" OR openfda.generic_name:"$query"',
          'limit': 10,
        },
      );

      final results = response.data['results'] as List;

      return results.map((item) {
        final openfda = item['openfda'] ?? {};

        return {
          'brandName':
              (openfda['brand_name'] as List?)?.firstOrNull ?? 'Unknown',
          'genericName':
              (openfda['generic_name'] as List?)?.firstOrNull ?? 'Unknown',
          'manufacturer':
              (openfda['manufacturer_name'] as List?)?.firstOrNull ?? 'Unknown',
          'purpose':
              (item['purpose'] as List?)?.firstOrNull ?? 'Not available',
        };
      }).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return [];
      }
      rethrow;
    }
  }
}
