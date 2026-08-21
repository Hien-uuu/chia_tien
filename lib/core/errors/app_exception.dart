/// Lỗi nghiệp vụ / hạ tầng — presentation map sang SnackBar.
class AppException implements Exception {
  AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
