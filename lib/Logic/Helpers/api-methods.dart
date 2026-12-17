import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' as Get;
import 'package:vodda_old/Logic/Helpers/token-methods.dart';
import '../../UI/Components/Popups/snackbar.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class RestApi {
  static bool isConnected = true;

  static const Duration _connectTimeout = Duration(seconds: 15);
  static const Duration _receiveTimeout = Duration(seconds: 30);

  static Dio _createDio() {
    Dio dio = Dio();
    dio.options.connectTimeout = _connectTimeout;
    dio.options.receiveTimeout = _receiveTimeout;
    return dio;
  }

  static Future<bool> _checkConnection() async {
    if (await Connectivity().checkConnectivity() == ConnectivityResult.none) {
      isConnected = false;
      return false;
    }
    isConnected = true;
    return true;
  }

  static responseHandler({
    Response? response,
    Function? successCallback,
    printResponse = false,
    popupMessage = true,
  }) async {
    if (response == null) {
      if (isConnected)
        showSnackbar(snackTypes.error, 'Server Error');
      else
        Navigator.of(
          Get.Get.context!,
        ).pushNamedAndRemoveUntil('/networkError', (route) => false);
    } else if (response.statusCode == 200) {
      if (printResponse) debugPrint('>>>response>>>${response.data}');
      if (successCallback != null) await successCallback();
    } else {
      debugPrint('error status code>>>>${response.statusCode}');
      if (popupMessage &&
          response.data != null &&
          response.data['message'] != null)
        showSnackbar(snackTypes.error, '${response.data['message'] ?? ''}');
    }
  }

  static Future<Response?> get(url, {query, useToken = true}) async {
    if (!await _checkConnection()) return null;
    try {
      Dio dio = _createDio();
      if (useToken) {
        final mytoken = await Token.getToken();
        if (mytoken != null) dio.options.headers["authorization"] = mytoken;
      }
      return await dio.get(url, queryParameters: query);
    } catch (e) {
      if (e is DioException && e.response != null) {
        return e.response;
      }
      isConnected = false;
      return null;
    }
  }

  static Future<Response?> post(url, {body = null, useToken = true}) async {
    if (!await _checkConnection()) return null;
    try {
      Dio dio = _createDio();
      if (useToken) {
        final mytoken = await Token.getToken();
        if (mytoken != null) dio.options.headers["authorization"] = mytoken;
      }
      dio.options.contentType = "multipart/form-data";
      var formData = body != null ? FormData.fromMap(body) : null;
      return await dio.post(url, data: formData);
    } catch (e) {
      if (e is DioException && e.response != null) {
        return e.response;
      }
      isConnected = false;
      return null;
    }
  }

  static Future<Response?> put(url, {body = null, useToken = true}) async {
    if (!await _checkConnection()) return null;
    try {
      Dio dio = _createDio();
      if (useToken) {
        final mytoken = await Token.getToken();
        if (mytoken != null) dio.options.headers["authorization"] = mytoken;
      }
      dio.options.contentType = "multipart/form-data";
      var formData = body != null ? FormData.fromMap(body) : null;
      return await dio.put(url, data: formData);
    } catch (e) {
      if (e is DioException && e.response != null) {
        return e.response;
      }
      isConnected = false;
      return null;
    }
  }

  static Future<Response?> delete(url, {body = null, useToken = true}) async {
    if (!await _checkConnection()) return null;
    try {
      Dio dio = _createDio();
      if (useToken) {
        final mytoken = await Token.getToken();
        if (mytoken != null) dio.options.headers["authorization"] = mytoken;
      }
      var formData = body != null ? FormData.fromMap(body) : null;
      return await dio.delete(url, data: formData);
    } catch (e) {
      if (e is DioException && e.response != null) {
        return e.response;
      }
      isConnected = false;
      return null;
    }
  }

  static Future<bool> download(
    url,
    savePath, {
    useToken = true,
    options = null,
  }) async {
    if (!await _checkConnection()) return false;
    try {
      Dio dio = _createDio();
      if (useToken) {
        final mytoken = await Token.getToken();
        if (mytoken != null) dio.options.headers["authorization"] = mytoken;
      }
      await dio.download(url, savePath, options: options);
      return true;
    } catch (e) {
      if (e is DioException && e.response != null) {
        debugPrint('download error>>>>${e.response?.statusCode}');
      }
    }
    return false;
  }
}
