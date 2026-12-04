class ResponseModel {
  ResponseModel({
    required this.data,
    required this.hasError,
    this.errorCode,
  });

  final dynamic data;
  final bool hasError;
  final int? errorCode;
}