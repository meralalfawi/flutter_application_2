import 'package:dio/dio.dart';

class DioHelper {
  static Dio? dio;

  static void init() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://wka.mobile.icomgroupdeveloper.org/wp-json/ms_lms/v2/',
        receiveDataWhenStatusError: true,
      ),
    );
  }

 static Future<Response> login({
  required String url,
  required Map<String, dynamic> data,
  String lang = 'en',
  String? token,
}) async {
  dio!.options.headers = {
    'Content-Type': 'application/json',
    'lang': lang,
    if (token != null) 'token': token,
  };

  final encodedQuery = data.entries.map((entry) {
    final key = Uri.encodeComponent(entry.key);
    final value = Uri.encodeComponent(entry.value.toString());
    return '$key=$value';
  }).join('&');

  final fullUrl = '$url?$encodedQuery';
  print("loginURL: ${dio!.options.baseUrl}$fullUrl");

  return await dio!.post(fullUrl);
}

  static Future<Response> getData({
  required String url,
  Map<String, dynamic>? query,
  String? token,
}) async {
  final fullUrl = '$url';
  print("dataURL: ${dio!.options.baseUrl}$fullUrl");

  return await dio!.get(
    url,
    queryParameters: query,
    options: Options(
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'token': '$token',
      },
    ),
  );
}

static Future<Response> postLessonQuestions({
  required String token,
  required int postId,
}) {
 
  print("dataURL: ${dio!.options.baseUrl}");
  return dio!.post(
    'lesson/questions',
    data: {
      'id': postId,
    },
    options: Options(
      headers: {
        'token': '$token',
       
      },
    ),
  );
}


static Future<Response> postComment({
  required int id,
  required String comment,
  int parent = 0,
  required String token,
}) async {
  dio!.options.headers = {
    'Content-Type': 'application/json',
    'token': token,
  };

  final data = {
    'id': 32192,
    'comment': comment,
    'parent': parent,
  };

  return await dio!.put('lesson/questions', data: data);
}

}
