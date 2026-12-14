class ApiConfig {
  static const String baseUrl =
      'https://6b1166a41d9340df4e96d47c.mockapi.io';

  static const String employeesEndpoint = '$baseUrl/employees';
  static const String storesEndpoint = '$baseUrl/stores';

  static const Duration timeoutDuration = Duration(seconds: 15);
}