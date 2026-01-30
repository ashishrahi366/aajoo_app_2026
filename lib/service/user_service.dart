// ignore_for_file: avoid_print

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:rent_home/models/booking_history_response_model.dart';
import 'package:rent_home/models/ongoing_reponse.dart';
import 'package:rent_home/models/user_review_model.dart';

class UserService {
  final _dio = Dio();
  UserService() {
    _dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 100,
    ));
  }
  final String baseUrl = 'https://api.aajoohomes.com';
  Future<BookingHistoryResponse> getBookingHistory() async {
    final url = '$baseUrl/user/booking-history';
    final token = await const FlutterSecureStorage().read(key: "user_token");
    _dio.options.headers['Authorization'] = 'Bearer $token';
    try {
      final response = await _dio.get(url);
      final json = response.data;

      return BookingHistoryResponse.fromJson(json);
    } on DioException catch (err) {
      throw _handleError(err);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserReviewResponse> getUserReviews() async {
    final token = await const FlutterSecureStorage().read(key: "user_token");
    _dio.options.headers['Authorization'] = 'Bearer $token';
    try {
      final response = await _dio.get("$baseUrl/review/host/user-review-list");
      final json = response.data;
      print(json);

      return UserReviewResponse.fromJson(json);
    } catch (e) {
      print(e);
      throw _handleError(e);
    }
  }

  Future<bool> addReview(Map<String, dynamic> reviewData) async {
    final url = '$baseUrl/user/review-add';
    final token = await const FlutterSecureStorage().read(key: "user_token");
    _dio.options.headers['Authorization'] = 'Bearer $token';
    try {
      final response = await _dio.post(url, data: reviewData);
      print(response.data);
      return response.data['success'];
    } on DioException catch (err) {
      throw _handleError(err);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(dynamic error) {
    if (error is DioException) {
      final response = error.response?.data;
      final message = response?['message'] ?? error.message;
      return Exception(message);
    }
    return Exception(error.toString());
  }

  Future<OnGoingBookingResponse> getOngoingBookings() async {
    final url = '$baseUrl/user/ongoing/bookings';
    final token = await const FlutterSecureStorage().read(key: "user_token");
    _dio.options.headers['Authorization'] = 'Bearer $token';

    try {
      final response = await _dio.post(url);
      final json = response.data;
      print(json);

      return OnGoingBookingResponse.fromJson(json);
    } on DioException catch (err) {
      throw _handleError(err);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<bool> uploadProfileImage(File imageFile) async {
    final url = '$baseUrl/user/add/profile-pic';
    final token = await const FlutterSecureStorage().read(key: "user_token");
    _dio.options.headers['Authorization'] = 'Bearer $token';

    try {
      // Create multipart form data
      final formData = FormData.fromMap({
        'user_image': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
      });

      // Send POST request
      final response = await _dio.post(url, data: formData);
      print(response.data);

      // Assuming the API returns a success field in the response
      return response.data['success'] ?? true;
    } on DioException catch (err) {
      throw _handleError(err);
    } catch (e) {
      throw _handleError(e);
    }
  }

// Helper method to parse dates in format dd-MM-yyyy
  DateTime _parseDate(String dateString) {
    final parts = dateString.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid date format: $dateString');
    }

    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]);

    return DateTime(year, month, day);
  }
}
