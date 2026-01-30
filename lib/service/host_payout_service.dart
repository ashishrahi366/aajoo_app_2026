import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:rent_home/models/payout_list_model.dart';

class HostPayoutService {
  final Dio _dio = Dio();
  final String baseUrl = 'https://api.aajoohomes.com/';
  HostPayoutService() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.contentType = 'application/json';
  }

  Future<bool> createPayoutRequest(int amount) async {
    const endpoint = "payout/request/create";
    final token = await FlutterSecureStorage().read(key: "user_token");
    _dio.options.headers['Authorization'] = 'Bearer $token';

    try {
      final response = await _dio.post(endpoint, data: {
        'amount': amount,
      });
      return response.data['success'];
    } on DioException catch (err) {
      _handleError(err);
      return false;
    } catch (e) {
      print("Error in creating payout request: $e");
      return false;
    }
  }

  Future<PayoutListResponse> getPayoutList() async {
    const endpoint = "payout/request/list";
    final token = await FlutterSecureStorage().read(key: "user_token");
    _dio.options.headers['Authorization'] = 'Bearer $token';

    try {
      final response = await _dio.get(endpoint);
      return PayoutListResponse.fromJson(response.data);
    } on DioException catch (err) {
      _handleError(err);
      throw Exception("Error in fetching payout list: $err");
    } catch (e) {
      print("Error in fetching payout list: $e");
      throw Exception("Error in fetching payout list: $e");
    }
  }

  void _handleError(DioException err) {
    if (err.response != null) {
      print('Error: ${err.response?.data}');
    } else {
      print('Error: ${err.message}');
    }
  }
}
