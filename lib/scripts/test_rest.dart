import 'dart:convert';
import 'dart:io';

void main() async {
  var url = Uri.parse('https://firestore.googleapis.com/v1/projects/fashion-store-app-d83b9/databases/(default)/documents/products/test_doc');
  var request = await HttpClient().patchUrl(url);
  request.headers.set('Content-Type', 'application/json');
  request.add(utf8.encode(jsonEncode({
    "fields": {
      "name": {"stringValue": "test"}
    }
  })));
  var response = await request.close();
  print('Status: ${response.statusCode}');
  var body = await response.transform(utf8.decoder).join();
  print(body);
}
