import 'package:flutter/cupertino.dart';

import 'package:stack_trace/stack_trace.dart';

import 'result.dart';

enum ExceptionType { dio, sharedPref, sqlite, unknown, stream, photoManager }

class Failure {
  final ExceptionType exceptionType;
  final String? title;
  final String message;
  final Object? error;
  final bool isSendReport;
  final StackTrace? stackTrace;
  final int? errCode;

  Failure( {
    this.exceptionType = ExceptionType.unknown,
    this.title,
    required this.message,
    StackTrace? trace,
    this.error,
    this.isSendReport = false,
    this.stackTrace,
    this.errCode,
  }) {
    debugPrint('''
        ++++++++FAILURE: $message, 
        STACK_TRACE: ${StackTrace.fromString(trace.toString())}
      ''');
  }

  Failure.info({
    this.exceptionType = ExceptionType.unknown,
    this.title,
    required this.message,
    StackTrace? trace,
    this.error,
    this.isSendReport = false,
    this.stackTrace,
    this.errCode,
  });

  Result<T> toResult<T>() {
    return Result.error(this);
  }
}

class FailureMsg {
  FailureMsg();
  // Failure onDio(DioException e, StackTrace? trace, {String? message}) {
  //   debugPrint('${trace != null ? Trace.from(trace) : null}');
  //   if (e.type == DioExceptionType.connectionTimeout ||
  //       e.type == DioExceptionType.receiveTimeout) {
  //     return Failure(message: translate.popupNoServerConnection);
  //   }
  //   if (e.type == DioExceptionType.sendTimeout) {
  //     return Failure(message: 'Превышенно время отправки.');
  //   }
  //   if (e.type == DioExceptionType.connectionError) {
  //     return Failure(
  //       message: translate.popupConnectionErr,
  //       error: e,
  //       isSendReport: false,
  //       stackTrace: trace,
  //       exceptionType: ExceptionType.dio,
  //       errCode: 504, //ERR_CONNECTION_TIMED_OUT
  //     );
  //   }

  //   if (e.response?.statusCode == 400) {
  //     return Failure(
  //       message: translate.popup400,
  //       error: e,
  //       isSendReport: true,
  //       stackTrace: trace,
  //       exceptionType: ExceptionType.dio,
  //     );
  //   }
  //   if (e.response?.statusCode == 403) {
  //     return Failure(
  //       message: translate.popup403,
  //       // error: e,
  //       // isSendReport: true,
  //       // stackTrace: trace,
  //       // exceptionType: ExceptionType.dio,
  //     );
  //   }
  //   if (e.response?.statusCode == 404) {
  //     return Failure(
  //       message: translate.popupBadRequest,
  //       error: e,
  //       isSendReport: true,
  //       stackTrace: trace,
  //       exceptionType: ExceptionType.dio,
  //     );
  //   }
  //   if (e.response?.statusCode == 500) {
  //     return Failure(
  //       message: translate.popupServerErr,
  //       error: e,
  //       isSendReport: true,
  //       stackTrace: trace,
  //       exceptionType: ExceptionType.dio,
  //     );
  //   }
  //   if (e.type == DioExceptionType.badResponse) {
  //     return Failure(
  //       message: '${e.message}',
  //       isSendReport: true,
  //       stackTrace: trace,
  //       exceptionType: ExceptionType.dio,
  //     );
  //   }
  //   return Failure(
  //     message: 'Unknown DioException, ${e.toString()}',
  //     isSendReport: true,
  //     stackTrace: trace,
  //     exceptionType: ExceptionType.dio,
  //   );
  // }

  Failure onUnknown(dynamic e, StackTrace trace) {
    debugPrint(
      'UNKNOWN: ${e.toString()} , STACK_TRACE: ${Trace.format(trace)}',
    );
    return Failure(
      message: e.toString(),
      title: 'Unknown error!',
      isSendReport: true,
      stackTrace: trace,
      exceptionType: ExceptionType.unknown,
    );
  }

  Failure onStream(dynamic e) {
    debugPrint("STREAM_ERRROR: ${e.toString()}");
    return Failure(
      message: 'Щось пішло не так...',
      error: e,
      isSendReport: true,
      exceptionType: ExceptionType.stream,
    );
  }
}
