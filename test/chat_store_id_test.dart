import 'package:flutter_test/flutter_test.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/chat/domain/repositories/chat_repository.dart';
import 'package:sixam_mart/features/notification/domain/models/notification_body_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Api implements ApiClient {
  String? uri;
  Map<String, String>? fields;

  @override
  Future<Response> getData(String uri, {Map<String, dynamic>? query, Map<String, String>? headers, bool handleError = true, bool moduleScoped = false, bool rawBody = false}) async {
    this.uri = uri;
    return const Response(statusCode: 200);
  }

  @override
  Future<Response> postMultipartData(String uri, Map<String, String> body, List<MultipartBody> multipartBody, {List<MultipartDocument>? multipartDoc, Map<String, String>? headers, bool handleError = true}) async {
    fields = body;
    return const Response(statusCode: 201);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Api api;
  late ChatRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    api = _Api();
    repository = ChatRepository(apiClient: api, sharedPreferences: await SharedPreferences.getInstance());
  });

  test('a new store thread is sent by store_id and never by receiver_id', () async {
    await repository.sendMessage('Hi', '', [], 66, 'vendor', null, storeId: 231);
    expect(api.fields!['store_id'], '231');
    expect(api.fields!.containsKey('receiver_id'), isFalse);
  });

  test('a reply goes by conversation_id even when the store is known', () async {
    await repository.sendMessage('Hi', '', [], 66, 'vendor', 845, storeId: 231);
    expect(api.fields!['conversation_id'], '845');
    expect(api.fields!.containsKey('store_id'), isFalse);
    expect(api.fields!.containsKey('receiver_id'), isFalse);
  });

  test('the other receivers keep receiver_id', () async {
    await repository.sendMessage('Hi', '', [], 77, 'delivery_man', null);
    expect(api.fields!['receiver_id'], '77');
  });

  test('a store thread is opened by store_id, an existing one by conversation_id', () async {
    await repository.getMessages(1, 66, 'vendor', null, storeId: 231);
    expect(api.uri, contains('store_id=231'));
    expect(api.uri, isNot(contains('vendor_id')));

    await repository.getMessages(1, 66, 'vendor', 845, storeId: 231);
    expect(api.uri, contains('conversation_id=845'));
    expect(api.uri, isNot(contains('store_id')));
  });

  test('the store id survives the trip through the chat route', () {
    final NotificationBodyModel body = NotificationBodyModel(restaurantId: 66, storeId: 231);
    expect(NotificationBodyModel.fromJson(body.toJson()).storeId, 231);
  });

  test('without a store the vendor lookup is unchanged', () async {
    await repository.getMessages(1, 66, 'vendor', null);
    expect(api.uri, contains('vendor_id=66'));
  });
}

// SUMMARY
// Checks that a chat with a store starts and is opened by the store's own id, that replies and existing threads use
// the conversation id, and that delivery-man and vendor-id lookups are left as they were.
