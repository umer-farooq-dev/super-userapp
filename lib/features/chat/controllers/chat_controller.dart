import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/chat/domain/models/chat_model.dart';
import 'package:sixam_mart/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart/features/chat/domain/services/chat_service_interface.dart';
import 'package:sixam_mart/features/chat/enums/user_type_enum.dart';
import 'package:sixam_mart/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/pusher_helper.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';

class ChatController extends GetxController implements GetxService {
  final ChatServiceInterface chatServiceInterface;
  ChatController({required this.chatServiceInterface});

  List<bool>? _showDate;
  List<bool>? get showDate => _showDate;
  
  bool _isSendButtonActive = false;
  bool get isSendButtonActive => _isSendButtonActive;
  
  final bool _isSeen = false;
  bool get isSeen => _isSeen;
  
  bool _isLoading= false;
  bool get isLoading => _isLoading;
  
  final List<Message>  _deliveryManMessage = [];
  List<Message> get deliveryManMessage => _deliveryManMessage;
  
  final List<Message>  _adminManMessage = [];
  List<Message> get adminManMessages => _adminManMessage;
  
  List <XFile>_chatImage = [];
  List<XFile> get chatImage => _chatImage;
  
  List <Uint8List>_chatRawImage = [];
  List<Uint8List> get chatRawImage => _chatRawImage;
  
  ChatModel?  _messageModel;
  ChatModel? get messageModel => _messageModel;
  
  ConversationsModel? _conversationModel;
  ConversationsModel? get conversationModel => _conversationModel;
  
  ConversationsModel? _searchConversationModel;
  ConversationsModel? get searchConversationModel => _searchConversationModel;

  ConversationsModel? _adminConversationModel;
  ConversationsModel? get adminConversationModel => _adminConversationModel;

  bool get hasAdmin => adminConversationModel?.conversations?.isNotEmpty ?? false;

  String _conversationType = UserType.vendor.name;
  
  NotificationBodyModel? _notificationBody;
  NotificationBodyModel? get notificationBody => _notificationBody;
  
  int? _selectedIndex;
  int? get selectedIndex => _selectedIndex;

  String _type = UserType.vendor.name;
  String? get type => _type;
  
  bool _clickTab = false;

  void setType(String type) {
    _type = type;
    update();
  }

  void setTabSelect() {
    _clickTab = !_clickTab;
  }

  Future<void> getConversationList(int offset, {String? type}) async {
    if(type != null && type.isNotEmpty) {
      _conversationType = type;
    }
    _searchConversationModel = null;
    ConversationsModel? conversationModel = await chatServiceInterface.getConversationList(offset, _conversationType);

    if(conversationModel != null) {
      if(offset == 1) {
        _conversationModel = conversationModel;
      }else {
        _conversationModel!.totalSize = conversationModel.totalSize;
        _conversationModel!.offset = conversationModel.offset;
        _conversationModel!.conversations!.addAll(conversationModel.conversations!);
      }
      int index0 = chatServiceInterface.setIndex(_conversationModel!.conversations);
      bool sender = chatServiceInterface.checkSender(_conversationModel!.conversations);
      if(index0 != -1 && !ResponsiveHelper.isDesktop(Get.context)) {
        if(sender) {
          _conversationModel!.conversations![index0]!.sender = User(
            id: 0, fName: Get.find<SplashController>().configModel!.businessName, lName: '',
            phone: Get.find<SplashController>().configModel!.phone, email: Get.find<SplashController>().configModel!.email,
            imageFullUrl: Get.find<SplashController>().configModel!.logoFullUrl,
          );
        }else {
          _conversationModel!.conversations![index0]!.receiver = User(
            id: 0, fName: Get.find<SplashController>().configModel!.businessName, lName: '',
            phone: Get.find<SplashController>().configModel!.phone, email: Get.find<SplashController>().configModel!.email,
            imageFullUrl: Get.find<SplashController>().configModel!.logoFullUrl,
          );
        }
      }
    }
    update();
  }

  List<Conversation?> conversationsOfType(List<Conversation?>? conversations, String type) {
    return chatServiceInterface.conversationsOfType(conversations, type);
  }

  Future<void> getAdminConversation() async {
    ConversationsModel? conversationModel = await chatServiceInterface.getConversationList(1, UserType.admin.name);

    if(conversationModel != null && conversationModel.conversations != null && conversationModel.conversations!.isNotEmpty) {
      _fillAdminParty(conversationModel.conversations!.first!);
    }
    _adminConversationModel = conversationModel;
    update();
  }

  // The admin side of a conversation comes back empty, so it is shown as the business.
  void _fillAdminParty(Conversation conversation) {
    final User business = User(
      id: 0, fName: Get.find<SplashController>().configModel!.businessName, lName: '',
      phone: Get.find<SplashController>().configModel!.phone, email: Get.find<SplashController>().configModel!.email,
      imageFullUrl: Get.find<SplashController>().configModel!.logoFullUrl,
    );
    if(conversation.receiverType == UserType.admin.name && conversation.receiver == null) {
      conversation.receiver = business;
    }else if(conversation.senderType == UserType.admin.name && conversation.sender == null) {
      conversation.sender = business;
    }
  }

  final Map<String, ({String source, DateTime at})> _pendingChatEvents = {};

  // A chat frame and its notification share no id, so the first one per conversation wins.
  bool claimChatEvent(String surface, Object? conversationId, String source) {
    final String key = '$surface:$conversationId';
    final DateTime now = DateTime.now();
    _pendingChatEvents.removeWhere((_, event) => now.difference(event.at) > const Duration(seconds: 10));
    final ({String source, DateTime at})? pending = _pendingChatEvents[key];
    if(pending != null && pending.source != source) {
      _pendingChatEvents.remove(key);
      return false;
    }
    _pendingChatEvents[key] = (source: source, at: now);
    return true;
  }

  // The list and an open chat both need the feed, so it closes only when neither is on screen.
  int _chatListHolders = 0;

  void joinChatListChannel() {
    _chatListHolders++;
    _subscribeChatList();
  }

  void leaveChatListChannel() {
    if(_chatListHolders > 0) {
      _chatListHolders--;
    }
    if(_chatListHolders == 0) {
      PusherHelper.unsubscribeChatList();
    }
  }

  void _subscribeChatList() {
    final int? customerId = Get.find<ProfileController>().userInfoModel?.id;
    if(_chatListHolders > 0 && customerId != null) {
      PusherHelper.subscribeChatList(customerId, applyChatListUpdate);
    }
  }

  void applyChatListUpdate(Map<String, dynamic> frame) {
    final Conversation row;
    try {
      row = Conversation.fromJson(frame);
    } catch (exception) {
      if(kDebugMode) {
        debugPrint('====> Chat list frame ignored, unreadable conversation: $exception');
      }
      return;
    }
    // Only someone else's new message also has a notification twin to race against.
    final bool hasNotificationTwin = frame['change'] == 'message_new' && row.lastMessage?.senderId != _myUserInfoId;
    if(hasNotificationTwin && !claimChatEvent('list', row.id, 'socket')) {
      if(kDebugMode) {
        debugPrint('====> Chat message via notification | conversation: ${row.id} | came first, reverb chat frame ignored');
      }
      return;
    }
    final bool isAdminChat = row.senderType == UserType.admin.name || row.receiverType == UserType.admin.name;
    if(kDebugMode) {
      debugPrint('====> Chat list update via reverb chat frame | conversation: ${row.id} | ${hasNotificationTwin ? 'came first' : frame['change']} | unread: ${row.unreadMessageCount}');
    }
    if(isAdminChat) {
      _fillAdminParty(row);
      _adminConversationModel = ConversationsModel(conversations: [row]);
    }
    final List<Conversation?>? conversations = _conversationModel?.conversations;
    if(conversations != null) {
      conversations.removeWhere((listed) => listed?.id == row.id);
      conversations.insert(0, row);
    }
    if(frame['change'] == 'message_seen') {
      _markOpenThreadSeen(row);
    }
    update();
  }

  // An unread reset on a thread whose last message is mine means the other side has read it.
  void _markOpenThreadSeen(Conversation row) {
    if(_messageModel?.conversation?.id != row.id || row.lastMessage?.senderId != _myUserInfoId) {
      return;
    }
    if(kDebugMode) {
      debugPrint('====> Chat read by the other side | conversation: ${row.id} | ticks turned');
    }
    for(final Message message in _messageModel?.messages ?? const <Message>[]) {
      if(message.senderId == _myUserInfoId) {
        message.isSeen = 1;
      }
    }
  }

  Future<void> searchConversation(String name) async {
    _searchConversationModel = ConversationsModel(
      conversations: [],
    );
    update();

    if(name.contains('admin') || name.contains('Admin') || name.contains('a') || name.contains('A')) {
      _searchConversationModel!.conversations = [];
      _searchConversationModel!.conversations!.add(Conversation(
        id: 0, senderId: 0, senderType: UserType.admin.name, receiverId: 0, receiverType: UserType.admin.name,
        unreadMessageCount: 0, lastMessageId: 0, lastMessageTime: '2024-07-14 11:05:20', createdAt: '2024-07-14T05:05:20.000000Z', updatedAt: '2024-07-14T05:05:20.000000Z',
        sender: User(
          id: 0, fName: Get.find<SplashController>().configModel!.businessName, lName: '',
          phone: Get.find<SplashController>().configModel!.phone, email: Get.find<SplashController>().configModel!.email,
          imageFullUrl: Get.find<SplashController>().configModel!.logoFullUrl,
        ),
        receiver: User(
          id: 0, fName: Get.find<SplashController>().configModel!.businessName, lName: '',
          phone: Get.find<SplashController>().configModel!.phone, email: Get.find<SplashController>().configModel!.email,
          imageFullUrl: Get.find<SplashController>().configModel!.logoFullUrl,
        ),
        lastMessage: Message(
          id: 0, conversationId: 0, senderId: 0, message: 'Welcome to Sixam Mart',
          createdAt: '2024-07-14T05:05:20.000000Z', updatedAt: '2024-07-14T05:05:20.000000Z',
        ),
      ));
    }

    ConversationsModel? searchConversationModel = await chatServiceInterface.searchConversationList(name);
    if(searchConversationModel != null) {
      for (var element in searchConversationModel.conversations!) {
        _searchConversationModel!.conversations!.add(element);
      }
    }
    update();
  }

  void removeSearchMode() {
    _searchConversationModel = null;
    update();
  }

  Future<void> getMessages(int offset, NotificationBodyModel? notificationBody, User? user, int? conversationID, {bool firstLoad = false}) async {
    Response? response;
    if(firstLoad) {
      _messageModel = null;
      _isSendButtonActive = false;
      _isLoading = false;
    }
    if(notificationBody == null || notificationBody.adminId != null) {
      response = await chatServiceInterface.getMessages(offset, 0, UserType.admin.name, null);
    } else if(notificationBody.restaurantId != null) {
      response = await chatServiceInterface.getMessages(offset, notificationBody.restaurantId, UserType.vendor.name, conversationID, storeId: notificationBody.storeId);
    } else if(notificationBody.deliverymanId != null) {
      response = await chatServiceInterface.getMessages(offset, notificationBody.deliverymanId, UserType.delivery_man.name, conversationID);
    } else if(conversationID != null) {
      response = await chatServiceInterface.getMessages(offset, notificationBody.restaurantId, UserType.vendor.name, conversationID);
    }

    if (response != null && ApiClient.isSuccessCode(response.statusCode) && response.body is Map<String, dynamic>) {
      if (offset == 1) {
        /// Unread-read
        if(conversationID != null && _conversationModel != null && !ResponsiveHelper.isDesktop(Get.context)) {
          int index0 = chatServiceInterface.findOutConversationUnreadIndex(_conversationModel!.conversations, conversationID);
          if(index0 != -1) {
            _conversationModel!.conversations![index0]!.unreadMessageCount = 0;
          }
        }
        if(Get.find<ProfileController>().userInfoModel == null) {
          await Get.find<ProfileController>().getUserInfo();
        }
        /// Manage Receiver
        _messageModel = ChatModel.fromJson(response.body);
        _subscribeOpenConversation();
        _subscribeChatList();
        if(_messageModel!.conversation == null) {
          _messageModel!.conversation = Conversation(sender: User(
            id: Get.find<ProfileController>().userInfoModel!.id, imageFullUrl: Get.find<ProfileController>().userInfoModel!.imageFullUrl,
            fName: Get.find<ProfileController>().userInfoModel!.fName, lName: Get.find<ProfileController>().userInfoModel!.lName,
          ), receiver: notificationBody!.adminId != null ? User(
            id: 0, fName: Get.find<SplashController>().configModel!.businessName, lName: '',
            imageFullUrl: Get.find<SplashController>().configModel!.logoFullUrl,
          ) : user);
        }
        _sortMessage(notificationBody!.adminId);
      }else {
        final ChatModel page = ChatModel.fromJson(response.body);
        _messageModel!.totalSize = page.totalSize;
        _messageModel!.offset = page.offset;
        _messageModel!.messages ??= <Message>[];
        _messageModel!.messages!.addAll(page.messages ?? <Message>[]);
      }
    }
    update();
  }

  void addSocketMessage(Map<String, dynamic> frame) {
    final List<Message>? messages = _messageModel?.messages;
    if(messages == null || '${_messageModel?.conversation?.id}' != '${frame['conversation_id']}') {
      return;
    }
    final Message message;
    try {
      message = Message.fromJson(Map<String, dynamic>.from(frame['message']));
    } catch (exception) {
      if(kDebugMode) {
        debugPrint('====> Chat socket frame ignored, unreadable message: $exception');
      }
      return;
    }
    // Messages have no id, so a copy already listed is matched by sender and time.
    final bool isListed = messages.any((listed) => listed.senderId == message.senderId && listed.createdAt == message.createdAt);
    final bool isFirst = isListed || message.senderId == _myUserInfoId || claimChatEvent('thread', frame['conversation_id'], 'socket');
    if(kDebugMode) {
      debugPrint(isListed ? '====> Chat message via reverb chat frame | already in the open chat'
          : isFirst ? '====> Chat message via reverb chat frame | came first, added to open chat'
          : '====> Chat message via notification | came first, reverb chat frame ignored');
    }
    if(isListed || !isFirst) {
      return;
    }
    reloadMessageWithNotification(message);
  }

  int? get _myUserInfoId => Get.find<ProfileController>().userInfoModel?.userInfo?.id;

  void _subscribeOpenConversation() {
    final int? conversationId = _messageModel?.conversation?.id;
    if(conversationId != null) {
      PusherHelper.subscribeConversation(conversationId, addSocketMessage);
    }
  }

  void leaveConversationChannel() {
    PusherHelper.unsubscribeConversation();
  }


  void pickImage(bool isRemove) async {
    if(isRemove) {
      _chatImage = [];
      _chatRawImage = [];
    }else {
      List<XFile> imageFiles = await ImagePicker().pickMultiImage(imageQuality: 40);
      for(XFile xFile in imageFiles) {
        if(_chatImage.length >= 5) {
          showCustomSnackBar('can_not_add_more_than_3_image'.tr);
          break;
        }else {
          _chatImage.add(xFile);
          _chatRawImage.add(await xFile.readAsBytes());
        }
      }
      _isSendButtonActive = true;
    }
    update();
  }

  void removeImage(int index, String messageText){
    _chatImage.removeAt(index);
    _chatRawImage.removeAt(index);
    if(_chatImage.isEmpty && messageText.isEmpty) {
      _isSendButtonActive = false;
    }
    update();
  }

  Future<Response?> sendMessage({required String message, required NotificationBodyModel? notificationBody, required int? conversationID, required int? index, String? orderId}) async {
    Response? response;
    _isLoading = true;
    update();
    
    List<MultipartBody> myImages = chatServiceInterface.processMultipartBody(_chatImage);
    
    if(notificationBody == null || notificationBody.adminId != null) {
      response = await chatServiceInterface.sendMessage(message, orderId ?? '', myImages, 0, UserType.admin.name, null);
    } else if(notificationBody.restaurantId != null) {
      response = await chatServiceInterface.sendMessage(message, '', myImages, notificationBody.restaurantId, UserType.vendor.name, conversationID, storeId: notificationBody.storeId);
    } else if(notificationBody.deliverymanId != null) {
      response = await chatServiceInterface.sendMessage(message, '', myImages, notificationBody.deliverymanId, UserType.delivery_man.name, conversationID);
    } else if(conversationID != null) {
      response = await chatServiceInterface.sendMessage(message, '', myImages, notificationBody.restaurantId, UserType.vendor.name, conversationID);
    }
    if (response != null && ApiClient.isSuccessCode(response.statusCode)) {
      _chatImage = [];
      _chatRawImage = [];
      _isSendButtonActive = false;
      _isLoading = false;
      _messageModel = ChatModel.fromJson(response.body);
      // A brand-new thread only gets its id from the first send, so it is joined here.
      _subscribeOpenConversation();
      final String? latestCreatedAt = (_messageModel?.messages?.isNotEmpty ?? false)
          ? _messageModel!.messages!.first.createdAt : null;
      if(latestCreatedAt != null) {
        final String latestTime = DateConverter.isoStringToLocalString(latestCreatedAt);
        if(index != null && _searchConversationModel != null) {
          _searchConversationModel!.conversations![index]!.lastMessageTime = latestTime;
        }else if(index != null && _conversationModel != null) {
          _conversationModel!.conversations![index]!.lastMessageTime = latestTime;
        }
      }
      final Conversation? sentConversation = _messageModel?.conversation;
      if(!hasAdmin && sentConversation != null
          && (sentConversation.senderType == UserType.admin.name || sentConversation.receiverType == UserType.admin.name)
          && !ResponsiveHelper.isDesktop(Get.context)) {
        await getAdminConversation();
      }
      if(Get.find<ProfileController>().userInfoModel?.userInfo == null && sentConversation?.sender != null) {
        Get.find<ProfileController>().updateUserWithNewData(sentConversation!.sender);
      }
      _sortMessage(notificationBody!.adminId);
      Future.delayed(const Duration(seconds: 2),() {
        getMessages(1, notificationBody, null, conversationID);
      });
    }
    update();
    return response;
  }

  void _sortMessage(int? adminId) {
    final Conversation? conversation = _messageModel?.conversation;
    if(conversation == null) {
      return;
    }
    if(conversation.receiverType == UserType.user.name
        || conversation.receiverType == UserType.customer.name) {
      User? receiver = conversation.receiver;
      conversation.receiver = conversation.sender;
      conversation.sender = receiver;
    }
    if(adminId != null) {
      conversation.receiver = User(
        id: 0, fName: Get.find<SplashController>().configModel!.businessName, lName: '',
        imageFullUrl: Get.find<SplashController>().configModel!.logoFullUrl,
      );
    }
  }

  void toggleSendButtonActivity() {
    _isSendButtonActive = !_isSendButtonActive;
    update();
  }

  void reloadMessageWithNotification(Message message) {
    _messageModel!.messages!.insert(0, message);
    update();
  }

  void setNotificationBody(NotificationBodyModel notificationBody) {
    _notificationBody = notificationBody;
    update();
  }

  void setSelectedIndex(int index) {
    _selectedIndex = index;
    update();
  }

}

// SUMMARY
// Holds the chat state: conversation lists, the open thread and its messages, picked images and send status.
// Loads and sends messages, and joins the socket channels that keep the open thread and the chat list live.
