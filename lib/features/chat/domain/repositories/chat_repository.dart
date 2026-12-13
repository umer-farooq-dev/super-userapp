import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart/features/chat/domain/repositories/chat_repository_interface.dart';
import 'package:sixam_mart/features/chat/enums/user_type_enum.dart';
import 'package:sixam_mart/util/app_constants.dart';

class ChatRepository implements ChatRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  ChatRepository({required this.apiClient, required this.sharedPreferences});

  @override
  Future getList({int? offset, bool conversationList = false, String? type, bool searchConversationalList = false, String? name}) async {
    if(conversationList) {
      return await _getConversationList(offset!, type!);
    }else if(searchConversationalList) {
      return await _searchConversationList(name!);
    }
  }

  Future<ConversationsModel?> _getConversationList(int offset, String type) async {
    ConversationsModel? conversationModel;
    Response response = await apiClient.getData('${AppConstants.conversationListUri}?limit=10&offset=$offset&type=$type');
    if(ApiClient.isSuccessCode(response.statusCode) && response.body is Map<String, dynamic>){
      conversationModel = ConversationsModel.fromJson(response.body);
    }
    return conversationModel;
  }

  Future<ConversationsModel?> _searchConversationList(String name) async {
    ConversationsModel? searchConversationModel;
    Response response = await apiClient.getData('${AppConstants.searchConversationListUri}?name=$name&limit=20&offset=1');
    if(ApiClient.isSuccessCode(response.statusCode) && response.body is Map<String, dynamic>) {
      searchConversationModel = ConversationsModel.fromJson(response.body);
    }
    return searchConversationModel;
  }

  @override
  Future<Response> getMessages(int offset, int? userID, String userType, int? conversationID, {int? storeId}) async {
    // A store and a vendor can share a number, so a store is only ever looked up by its own key.
    final String key = conversationID != null ? 'conversation_id' : storeId != null ? 'store_id' : userType == UserType.admin.name ? 'admin_id'
        : userType == UserType.vendor.name ? 'vendor_id' : 'delivery_man_id';
    return await apiClient.getData('${AppConstants.messageListUri}?$key=${conversationID ?? storeId ?? userID}&offset=$offset&limit=10');
  }

  @override
  Future<Response> sendMessage(String message, String orderId, List<MultipartBody> images, int? userID, String userType, int? conversationID, {int? storeId}) async {
    Map<String, String> fields = {};
    if(orderId.isNotEmpty) {
      fields.addAll({'order_id': orderId});
    }
    fields.addAll({'message': message, 'receiver_type': userType, 'offset': '1', 'limit': '10'});
    if(conversationID != null) {
      fields.addAll({'conversation_id': conversationID.toString()});
    }else if(storeId != null) {
      fields.addAll({'store_id': storeId.toString()});
    }else {
      fields.addAll({'receiver_id': userID.toString()});
    }
    return await apiClient.postMultipartData(AppConstants.sendMessageUri, fields, images);
  }

  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int? id) {
    throw UnimplementedError();
  }

  @override
  Future get(String? id) {
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body, int? id) {
    throw UnimplementedError();
  }

}