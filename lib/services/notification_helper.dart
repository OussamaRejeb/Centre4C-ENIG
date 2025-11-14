import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart' as auth;

class NotificationService {
  static Future<String> getAccessToken() async {
    final serviceAccountJson = <String, String>{
      "type": "service_account",
      "project_id": "centre-52bbb",
      "private_key_id": "344ebfd4c4fc15f4e8f5a960c034bddd46fed8fb",
      "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQDa139AzlI9DKwJ\n4qHERmPNhT/L0b+E844NUeQ1Dp2eHlqbH5GGEHHAyyQBVYVbGiXZST7f2qXj8YuE\nh+qjmn8v+jijwJqFmetYE8rl9XEZrcuTvKC4P5gz4w6GMKxAAkmiSdGrUjv9KHCw\nlLC/ie/gb0Kf73EQETkEWVwE5rzJD3GyPiIRRamqN+2rciRSEuvUOtK9xEoORP0G\ntyr6KjUMbrckQoXWWAlWBWfWMe5b6MRr3pFafEJKP1OYrOwLi73vNgFkzMT0yg0B\npMD/JdtyazjaLr9Kwmdso7ZeV8spHZ91L87jizD1rXmPtzmFUiXp8SU/7AxRaaLW\nwMF7mepPAgMBAAECggEAE6RMNsqt5UPaEchma4xD0Jej77fDivvPOqZ90eieFf80\nc6rZhWERd1PkRz21SprQsy1t+BU9rCAAZ+SebJEP1wRhiV+z9BzUsOLp5EpAx09q\n2mI6Qf9B5RpShzx0IV9Ihkk+M98dekM4cL46aklHn0BtMuyrRwgSCDAQYHI97IUM\nrliZFmFXnPZ19xy1K783dAevd2vm5BhORTRShCJaqZuVAHo/R6TSaBdJjRPHzES0\nBAY4UnvCExUPXfmfHf9EY7INC5NyVpRoGQYMV5G+ljYcTk+u7vCFwyHSiqlItrI4\n8ZgseoTzSocF9L7UJeLl9vD4Bhv/TJmjgf4ibBFXcQKBgQDoc8x4fzFBKI9hnb5j\nxI7LIn8xj+FLzX59g/4sYIrRCEaLZP5UZh9cfRN7HO61MZkIglJtHmLeAy6T8rYG\n7WbcP87NMIIRJ2+ooaW5TlBTeltk/QmyFmW2EYP/eh9mdc1zoJ6O8VSQpB80F4Wl\n6IEt5z6NM+uJpZjmHiyBYFOfcQKBgQDxArwqp+42FLid6nbNewn4EEbvNzaXZcvX\nsvKSKyCi4nBgFhSoFRcnfpYREAtXDD7SJE43oRKSImKzmxld/kMvRVn0qFPRCkW5\n6XssYaSoNoc2lpb8tjtW4f4yBXxHE+eGdQLWYGt75GP0baJ0NbRyb5dM3/M/ZboW\nPR/gwcTFvwKBgQCKurmYXIi/034nCybaki+Kim8Q3Ebgn6bTMBhc0c1nTaIUhVTI\neB5Va4xZ2H2ahBxKGMUqvIzS5WFCCQOcBMlzv10j1sR5imi4YqjufA+ykn7DOcU0\nlOtlCvUVXwQoeTwBuyWGN/95R4ob48Hur2GRTMZnLUpwXvVuuSlkmWGu8QKBgQCw\nGX1/9YA7B9z1lfIEphhcpxgNhlxfN0RAcUKIxvZrzeSqcLfbML3gX8Aq63w9uHbW\neSylvQ2itXlFHtjkMvrIOXZHLA9COK1F8HHNtfLn7h/SJSphsI2fKDXiOtvZ25Na\nTXkrRvyCZBkc6la/btZQn3T/+Mr10dCsmzEFus+aZQKBgFi7bSlFu1IyToVi51ml\nQ8DWT30Gi/h6k8Wv/v+L+mwOcHeRoCaoS3rB+DcOVvQghpswUCeuf8nGgFlxMNdi\n6vDLRzC4Yz6j7xU5addKbpJw/ZCF950HjXXnyEmZIZfETZyuB6Y/eQS+uvXD+85h\nJF5MZYjMLVXwbMunUrbccOwL\n-----END PRIVATE KEY-----\n",
      "client_email": "centre-52bbb@appspot.gserviceaccount.com",
      "client_id": "104217106916402157914",
      "auth_uri": "https://accounts.google.com/o/oauth2/auth",
      "token_uri": "https://oauth2.googleapis.com/token",
      "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
      "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/centre-52bbb%40appspot.gserviceaccount.com",
      "universe_domain": "googleapis.com"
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

// static Future<void> sendToDevice(String deviceToken, {required String title, required String body}) async {
//   final String accessToken = await getAccessToken();
//   const String endpointFCM = 'https://fcm.googleapis.com/v1/projects/centre-52bbb/messages:send';
//
//   final Map<String, dynamic> message = {
//     "message": {
//       "token": deviceToken,
//       "notification": {
//         "title": title,
//         "body": body
//       },
//       "data": {
//         "type": "certification",
//         "click_action": "FLUTTER_NOTIFICATION_CLICK"
//       }
//     }
//   };
//
//   try {
//     final response = await http.post(
//       Uri.parse(endpointFCM),
//       headers: {
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer $accessToken'
//       },
//       body: jsonEncode(message),
//     );
//
//     if (response.statusCode != 200) {
//       throw Exception('Failed to send notification: ${response.body}');
//     }
//   } catch (e) {
//     throw Exception('Error sending notification: $e');
//   }
// }
}