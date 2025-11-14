import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart' as auth;

class NotificationService {
  static Future<String> getAccessToken() async {
    final serviceAccountJson = <String, String>{
      //Services.env
    }
    ;

    List<String> scopes = [
      "https://www.googleapis.com/auth/firebase.messaging"
    ];

    final client = await auth.clientViaServiceAccount(
      auth.ServiceAccountCredentials.fromJson(serviceAccountJson),
      scopes,
    );

    try {
      final credentials = await auth.obtainAccessCredentialsViaServiceAccount(
        auth.ServiceAccountCredentials.fromJson(serviceAccountJson),
        scopes,
        client,
      );
      return credentials.accessToken.data;
    } finally {
      client.close();
    }
  }

  static Future<void> debugTestAuth() async {
    try {
      final token = await getAccessToken();
      print("Success! Token: ${token.substring(0, 20)}...");
    } catch (e) {
      print("FAILED: $e");
    }
  }
  static Future<void> sendToTopic(String topic, {String? title, String? body, String? route}) async {
    final String accessToken = await getAccessToken();
    const String endpointFCM = 'https://fcm.googleapis.com/v1/projects/centre-52bbb/messages:send';

    final Map<String, dynamic> message = {
      "message": {
        "topic": topic,
        "notification": {
          "title": title,
          "body": body,
        },
        "data": {
          "click_action": "FLUTTER_NOTIFICATION_CLICK",
          "route": route ?? "/mainScreen"
        }
      }
    };

    try {
      final response = await http.post(
        Uri.parse(endpointFCM),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken'
        },
        body: jsonEncode(message),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to send notification: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error sending notification: $e');
    }
  }

}