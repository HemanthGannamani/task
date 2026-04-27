class AppConstants {
  // Replace '10.0.2.2' with your local IP if testing on a physical device
  // For Android Emulator use '10.0.2.2', for physical devices use your local IP
  // Use your live domain for the backend
  static const String baseUrl = 'https://taskn.hacksinfo.org/api/v1';
  
  // API Endpoints
  static const String authUrl = '$baseUrl/auth';
  static const String tasksUrl = '$baseUrl/tasks';
  static const String timeLogsUrl = '$baseUrl/time-logs';
  static const String reportsUrl = '$baseUrl/reports';
  static const String analyticsUrl = '$baseUrl/analytics';
}
