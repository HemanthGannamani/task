class AppConstants {
  // Local Server: Use your laptop's current IP (192.168.1.7) for physical Android device testing
  static const String baseUrl = 'http://192.168.1.7:6050/api/v1';
  
  // Production Server:
  // static const String baseUrl = 'https://taskn.hacksinfo.org/api/v1';
  
  // API Endpoints
  static const String authUrl = '$baseUrl/auth';
  static const String tasksUrl = '$baseUrl/tasks';
  static const String timeLogsUrl = '$baseUrl/time-logs';
  static const String reportsUrl = '$baseUrl/reports';
  static const String analyticsUrl = '$baseUrl/analytics';
}
