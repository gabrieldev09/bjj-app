import 'dart:convert';

import 'package:app/repositories/package_info.repository.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

String urlFor(String path) {
  // final serverUrl = FirebaseRemoteConfigRepository.instance.getString(
  //   "serverUrl",
  // );

  final serverUrl = "https://api.bjj-app.xyz";

  return "$serverUrl$path";
}

Future<String?> accessToken() async {
  FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  User? user = firebaseAuth.currentUser;
  if (user == null) {
    return null;
  }
  String? token = await user.getIdToken();
  return token;
}

Future<Response<T>> postBasicAuth<T>(String path, {username, password}) async {
  final dio = Dio();
  final basicAuth = 'Basic ${base64Encode(utf8.encode('$username:$password'))}';
  dio.options.headers['Authorization'] = basicAuth;
  return dio.post(path);
}

Future<Response<T>> post<T>(
  String path, {
  data,
  Map<String, dynamic>? queryParameters,
  Options? options,
  CancelToken? cancelToken,
  ProgressCallback? onSendProgress,
  ProgressCallback? onReceiveProgress,
}) async {
  final dio = await _buildDio();
  if (kDebugMode) {
    print("POST $path");
  }
  return dio.post(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
    onReceiveProgress: onReceiveProgress,
    onSendProgress: onSendProgress,
  );
}

Future<Response<T>> put<T>(
  String path, {
  data,
  Map<String, dynamic>? queryParameters,
  Options? options,
  CancelToken? cancelToken,
  ProgressCallback? onSendProgress,
  ProgressCallback? onReceiveProgress,
}) async {
  final dio = await _buildDio();
  if (kDebugMode) {
    print("PUT $path");
  }
  return dio.put(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
    onReceiveProgress: onReceiveProgress,
    onSendProgress: onSendProgress,
  );
}

Future<Response<T>> delete<T>(
  String path, {
  data,
  Map<String, dynamic>? queryParameters,
  Options? options,
  CancelToken? cancelToken,
}) async {
  final dio = await _buildDio();
  if (kDebugMode) {
    print("DELETE $path");
  }
  return dio.delete(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
  );
}

Future<Response<T>> get<T>(
  String path, {
  Map<String, dynamic>? queryParameters,
  Options? options,
  CancelToken? cancelToken,
  ProgressCallback? onReceiveProgress,
}) async {
  final dio = await _buildDio();

  if (queryParameters != null) {
    if (kDebugMode) {
      print("GET $path => $queryParameters");
    }
  } else {
    if (kDebugMode) {
      print("GET $path");
    }
  }

  return dio.get(
    path,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
    onReceiveProgress: onReceiveProgress,
  );
}

Future<Response> download(
  String urlPath,
  savePath, {
  ProgressCallback? onReceiveProgress,
  Map<String, dynamic>? queryParameters,
  CancelToken? cancelToken,
  bool deleteOnError = true,
  String lengthHeader = Headers.contentLengthHeader,
  data,
  Options? options,
}) async {
  final dio = await _buildDio();
  return dio.download(
    urlPath,
    savePath,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
    onReceiveProgress: onReceiveProgress,
  );
}

Future<Dio> _buildDio() async {
  final token = await accessToken();
  final dio = Dio(
    BaseOptions(
      headers: {
        "Authorization": "Bearer $token",
        "X-App-Version": PackageInfoRepository.instance.appVersion,
      },
    ),
  );
  return dio;
}

Future<String?> getFcmToken() async {
  return await FirebaseMessaging.instance.getToken();
}
