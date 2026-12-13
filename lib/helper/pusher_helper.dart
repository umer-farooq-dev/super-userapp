import 'dart:async';
import 'dart:convert';

import 'package:dart_pusher_channels/dart_pusher_channels.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/config_model.dart';
import 'package:sixam_mart/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/ride_share_module/ride_order/controllers/ride_controller.dart';
import 'package:sixam_mart/features/ride_share_module/ride_order/domain/models/ride_live_location_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/notification_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';


class PusherHelper{
  static void _log(String message) {
    if(kDebugMode) {
      debugPrint('====> Socket | $message');
    }
  }

  static PusherChannelsClient?  pusherClient;
  static Uri? _rideSocketUri;
  static Timer? _rideConnectWatchdog;

  static DateTime? _rideDialledAt;
  static int _rideDialAttempt = 0;
  static const List<Duration> _rideRetryWaits = [
    Duration(seconds: 10), Duration(seconds: 15), Duration(seconds: 20),
    Duration(seconds: 30), Duration(seconds: 45), Duration(seconds: 60),
  ];

  static Future<void> initializePusher({bool retry = false}) async{
    if(!retry) {
      _rideDialAttempt = 0;
    }
    final PusherChannelsOptions? options = _socketOptions();
    if(options == null) {
      // Not retried from here: the next /config answer or app resume dials again.
      return;
    }
    if(pusherClient != null && _rideSocketUri != options.uri) {
      _log('ride socket address changed ($_rideSocketUri -> ${options.uri}), redialling');
      disconnectPusher();
    }
    if(pusherClient != null) {
      final bool connected = Get.find<SplashController>().pusherConnectionStatus == 'Connected';
      final bool dialling = _rideDialledAt != null
          && DateTime.now().difference(_rideDialledAt!) < AppConstants.rideSocketDialGrace;
      if(connected || dialling) {
        _log('ride socket dial skipped: ${connected ? 'already connected' : 'a dial started ${DateTime.now().difference(_rideDialledAt!).inSeconds}s ago is still in its grace'}');
        return;
      }
      _log('ride socket stale (not connected, past the dial grace), redialling');
      disconnectPusher();
    }
    if(!GetPlatform.isMobile) {
      _log('ride socket not dialled: not a mobile platform');
      return;
    }

    late final PusherChannelsClient client;
    client = PusherChannelsClient.websocket(
      options: options,
      connectionErrorHandler: (exception, trace, refresh) async {
        Get.find<SplashController>().setPusherStatus('Disconnected');
        // Backed off: refreshing straight away loops as fast as the error comes back while the
        // server is unreachable.
        final Duration wait = _rideRetryWaits[_rideErrorAttempt.clamp(0, _rideRetryWaits.length - 1)];
        _rideErrorAttempt++;
        _log('ride socket error #$_rideErrorAttempt (${options.uri}): $exception | retrying in ${wait.inSeconds}s');
        _rideErrorRetry?.cancel();
        _rideErrorRetry = Timer(wait, () {
          if(!identical(pusherClient, client)) {
            _log('ride socket error retry dropped: that client was replaced or disconnected');
            return;
          }
          _log('ride socket error retry: reconnecting ${options.uri}');
          refresh();
        });
      },
    );

    bool wasConnected = false;
    client.lifecycleStream.listen((PusherChannelsClientLifeCycleState state) {
      _log('ride socket state: ${state.name}');
      final bool isConnected = state == PusherChannelsClientLifeCycleState.establishedConnection;
      if(isConnected) {
        _rideConnectWatchdog?.cancel();
        _rideErrorRetry?.cancel();
        _rideDialAttempt = 0;
        _rideErrorAttempt = 0;
        _log('ride socket connected: ${options.uri}');
      }
      Get.find<SplashController>().setPusherStatus(isConnected ? 'Connected' : 'Disconnected');
      if(isConnected) {
        _riderLocationChannel?.subscribeIfNotUnsubscribed();
        _resubscribeTripChannels();
        for(final _TrackedChannel tracked in _trackedChannels) {
          tracked.channel?.subscribeIfNotUnsubscribed();
        }
        Get.find<RideController>().reconcileRideStatus();
      } else if(wasConnected && identical(pusherClient, client) && state != PusherChannelsClientLifeCycleState.disposed) {
        // The watchdog only covered the first dial. A live connection that drops and cannot recover
        // on its own would otherwise stay down until the app is resumed.
        _log('ride socket dropped after being connected, arming redial watchdog');
        _armRideWatchdog(client, options.uri);
      }
      wasConnected = isConnected;
    });

    pusherClient = client;
    _rideSocketUri = options.uri;
    _bindRiderLocation();
    _tripIds.forEach(_bindTripChannels);
    _trackedChannels.forEach(_bindTrackedChannel);
    _rideDialledAt = DateTime.now();

    _log('ride socket dialling ${options.uri} (${retry ? 'retry, attempt ${_rideDialAttempt + 1}' : 'fresh'})');
    _armRideWatchdog(client, options.uri);

    await client.connect();
  }

  static Timer? _rideErrorRetry;
  static int _rideErrorAttempt = 0;

  static void _armRideWatchdog(PusherChannelsClient client, Uri uri) {
    final Duration wait = _rideRetryWaits[_rideDialAttempt.clamp(0, _rideRetryWaits.length - 1)];
    _rideDialAttempt++;
    _rideConnectWatchdog?.cancel();
    _rideConnectWatchdog = Timer(wait, () {
      if(!identical(pusherClient, client)) {
        return;
      }
      if(Get.find<SplashController>().pusherConnectionStatus == 'Connected') {
        _log('ride socket watchdog: connected within ${wait.inSeconds}s, nothing to do');
        return;
      }
      _log('ride socket silent after ${wait.inSeconds}s, redialling $uri');
      disconnectPusher();
      initializePusher(retry: true);
    });
  }

  static void disconnectPusher() {
    if(pusherClient != null) {
      _log('ride socket disconnected ($_rideSocketUri)');
    }
    _rideConnectWatchdog?.cancel();
    _rideConnectWatchdog = null;
    _rideErrorRetry?.cancel();
    _rideErrorRetry = null;
    _rideDialledAt = null;
    _releaseRiderLocation();
    _releaseTripChannels();
    _trackedChannels.forEach(_releaseTrackedChannel);
    pusherClient?.dispose();
    pusherClient = null;
    _rideSocketUri = null;
    Get.find<SplashController>().setPusherStatus('Disconnected');
  }

  static final _TrackedChannel _notifications = _TrackedChannel('notification');
  static final _TrackedChannel _conversation = _TrackedChannel('message.sent');
  static final _TrackedChannel _chatList = _TrackedChannel('chat-list.updated');
  static final List<_TrackedChannel> _trackedChannels = [_notifications, _conversation, _chatList];

  static void subscribeNotifications() {
    final int? customerId = Get.find<ProfileController>().userInfoModel?.id;
    if(!AuthHelper.isLoggedIn() || customerId == null) {
      return;
    }
    _trackChannel(_notifications, 'private-notifications.customer.$customerId',
      (payload) => NotificationHelper.handleForegroundMessage(RemoteMessage(data: payload)));
    _trackedChannels.where((_TrackedChannel tracked) => tracked.channel == null).forEach(_bindTrackedChannel);
  }

  static void subscribeConversation(int conversationId, void Function(Map<String, dynamic>) onMessage) {
    _trackChannel(_conversation, 'private-conversation.$conversationId', onMessage);
  }

  static void unsubscribeConversation() => _untrackChannel(_conversation);

  static void subscribeChatList(int customerId, void Function(Map<String, dynamic>) onUpdate) {
    _trackChannel(_chatList, 'private-chat-list.customer.$customerId', onUpdate);
  }

  static void unsubscribeChatList() => _untrackChannel(_chatList);

  static void endSocketSession() {
    _trackedChannels.forEach(_untrackChannel);
  }

  static void _trackChannel(_TrackedChannel tracked, String channelName, void Function(Map<String, dynamic>) onEvent) {
    if(tracked.name == channelName) {
      return;
    }
    _untrackChannel(tracked);
    tracked.name = channelName;
    tracked.onEvent = onEvent;
    _bindTrackedChannel(tracked);
  }

  static void _untrackChannel(_TrackedChannel tracked) {
    tracked.channel?.unsubscribe();
    _releaseTrackedChannel(tracked);
    tracked.name = null;
    tracked.onEvent = null;
  }

  static void _bindTrackedChannel(_TrackedChannel tracked) {
    final PusherChannelsClient? client = pusherClient;
    final String? channelName = tracked.name;
    // Chat channels wait for the signed-in session the notification channel stands for.
    if(client == null || channelName == null || _notifications.name == null) {
      return;
    }
    final PrivateChannel channel = _privateChannel(client, channelName);
    tracked.events = channel.bind(tracked.eventName).listen((event) {
      final Map<String, dynamic>? frame = _decodeEventData(event.data);
      if(frame != null) {
        tracked.onEvent?.call(frame);
      }
    });
    channel.subscribe();
    tracked.channel = channel;
  }

  static void _releaseTrackedChannel(_TrackedChannel tracked) {
    tracked.events?.cancel();
    tracked.events = null;
    tracked.channel = null;
  }

  static PrivateChannel _privateChannel(PusherChannelsClient client, String channelName) {
    // A cached instance keeps authorising with the token it was built with, which a re-login replaces.
    final PrivateChannel channel = client.privateChannel(channelName, forceCreateNewInstance: true, authorizationDelegate:
      EndpointAuthorizableChannelTokenAuthorizationDelegate.forPrivateChannel(
        authorizationEndpoint: Uri.parse('${AppConstants.baseUrl}${AppConstants.notificationSocketAuthUri}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${Get.find<AuthController>().getUserToken()}',
        },
        onAuthFailed: (exception, trace) {
          _log('channel auth refused for $channelName: $exception');
        },
      ),
    );
    return channel;
  }

  static Map<String, dynamic>? _decodeEventData(dynamic data) {
    try {
      return Map<String, dynamic>.from(data is String ? jsonDecode(data) : data);
    } catch (exception) {
      return null;
    }
  }

  static PusherChannelsOptions? _socketOptions() {
    final SplashController splashController = Get.find<SplashController>();
    final ConfigModel? config = splashController.configModel;
    final String? url = config?.websocketUrl;
    final String? key = config?.webSocketKey;

    final List<String> missing = [
      if(!splashController.hasServerConfig) 'the server /config has not answered yet (cached config only)',
      if(!(config?.websocketEnabled ?? false)) 'websocket_status is off in /config',
      if(url == null || url.isEmpty) 'websocket_url is empty',
      if(key == null || key.isEmpty) 'websocket_key is empty',
    ];
    if(missing.isNotEmpty) {
      _log('socket not dialled: ${missing.join('; ')}');
      return null;
    }

    final String scheme = config!.webSocketScheme == 'https' ? 'wss' : 'ws';

    final int port = config.webSocketPort ?? (scheme == 'wss' ? 443 : 6001);

    final PusherChannelsOptions options = PusherChannelsOptions.fromHost(
      scheme: scheme,
      host: url!.replaceFirst(RegExp(r'^wss?://'), '').replaceFirst(RegExp(r'/$'), ''),
      key: key!,
      port: port,
    );
    return options;
  }

  static String? _riderLocationChannelName;
  static PublicChannel? _riderLocationChannel;
  static StreamSubscription<ChannelReadEvent>? _riderLocationEvents;
  static void Function(double, double, List<dynamic>?)? _onRiderLocation;

  static void subscribeRiderLocation(String deliveryManId, void Function(double latitude, double longitude, List<dynamic>? points) onFix) {
    final String channelName = 'dm_location_$deliveryManId';
    if(_riderLocationChannelName == channelName) {
      _onRiderLocation = onFix;
      if(_riderLocationChannel == null) {
        _bindRiderLocation();
      }
      return;
    }
    unsubscribeRiderLocation();
    _log('rider location subscribe: $channelName${pusherClient == null ? ' (deferred: ride socket not dialled yet)' : ''}');
    _riderLocationChannelName = channelName;
    _onRiderLocation = onFix;
    _bindRiderLocation();
  }

  static void unsubscribeRiderLocation() {
    if(_riderLocationChannelName != null) {
      _log('rider location unsubscribe: $_riderLocationChannelName');
    }
    _riderLocationChannel?.unsubscribe();
    _releaseRiderLocation();
    _riderLocationChannelName = null;
    _onRiderLocation = null;
  }

  static void _releaseRiderLocation() {
    _riderLocationEvents?.cancel();
    _riderLocationEvents = null;
    _riderLocationChannel = null;
  }

  static void _bindRiderLocation() {
    final PusherChannelsClient? client = pusherClient;
    final String? channelName = _riderLocationChannelName;
    if(client == null || channelName == null) {
      return;
    }
    final PublicChannel channel = client.publicChannel(channelName);
    _riderLocationEvents = channel.bind(channelName).listen((event) {
      final Map<String, dynamic>? frame = _decodeEventData(event.data);
      final double? latitude = double.tryParse('${frame?['latitude']}');
      final double? longitude = double.tryParse('${frame?['longitude']}');
      if(latitude == null || longitude == null) {
        return;
      }
      // Every fix the driver's app collected since the last event, not just the newest of them.
      _onRiderLocation?.call(latitude, longitude, frame?['points'] as List?);
    });
    channel.subscribeIfNotUnsubscribed();
    _riderLocationChannel = channel;
  }

  PublicChannel? publicChannel;
  StreamSubscription<ChannelReadEvent>? _driverStatusEvents;

  bool pusherDriverStatus({required String deliverymanId, required Function(RecordLocationBodyModel) onLocationReceived}){
    final PusherChannelsClient? client = pusherClient;
    if(client == null) {
      return false;
    }
    String channel = 'dm_location_$deliverymanId';

    publicChannel = client.publicChannel(channel);
    publicChannel?.subscribeIfNotUnsubscribed();

    _driverStatusEvents = publicChannel?.bind(channel).listen((event) {
      onLocationReceived(RecordLocationBodyModel(
        latitude: jsonDecode(event.data)['latitude'],
        longitude: jsonDecode(event.data)['longitude'],
        location: jsonDecode(event.data)['location'],
      ));
    });
    return true;
  }

  static final Set<String> _tripIds = {};
  static final Map<String, List<_TripChannel>> _tripChannels = {};

  static void subscribeTripChannels(String tripId) {
    _tripIds.add(tripId);
    _bindTripChannels(tripId);
  }

  static void unsubscribeTripChannels(String? tripId) {
    if(!_tripIds.remove(tripId)) {
      return;
    }
    _log('trip channels unsubscribe: $tripId');
    for(final _TripChannel tripChannel in _tripChannels.remove(tripId) ?? []) {
      tripChannel.events.cancel();
      tripChannel.channel.unsubscribe();
    }
  }

  static void _bindTripChannels(String tripId) {
    final PusherChannelsClient? client = pusherClient;
    if(client == null || _tripChannels.containsKey(tripId)) {
      return;
    }
    final Map<String, void Function(ChannelReadEvent)> handlers = {
      'driver-location-updated': _onDriverLocationUpdated,
    };
    _tripChannels[tripId] = [
      for(final MapEntry<String, void Function(ChannelReadEvent)> handler in handlers.entries)
        _bindTripChannel(client, '${handler.key}.$tripId', handler.value),
    ];
  }

  static _TripChannel _bindTripChannel(PusherChannelsClient client, String eventName, void Function(ChannelReadEvent) onEvent) {
    final PrivateChannel channel = _privateChannel(client, 'private-$eventName');
    final StreamSubscription<ChannelReadEvent> events = channel.bind(eventName).listen(onEvent);
    channel.subscribe();
    return (channel: channel, events: events);
  }

  static void _resubscribeTripChannels() {
    for(final List<_TripChannel> tripChannels in _tripChannels.values) {
      for(final _TripChannel tripChannel in tripChannels) {
        tripChannel.channel.subscribeIfNotUnsubscribed();
      }
    }
  }

  static void _releaseTripChannels() {
    for(final List<_TripChannel> tripChannels in _tripChannels.values) {
      for(final _TripChannel tripChannel in tripChannels) {
        tripChannel.events.cancel();
      }
    }
    _tripChannels.clear();
  }

  static void _onDriverLocationUpdated(ChannelReadEvent event) {
    debugPrint('---------> location update by puhser 1: ${event.data}');
    Get.find<RideController>().onDriverLocationUpdated(RideLiveLocation.fromJson(jsonDecode(event.data!)));
  }

  void pusherDisconnectPusher(){
    _driverStatusEvents?.cancel();
    publicChannel?.unsubscribe();
  }
}

typedef _TripChannel = ({PrivateChannel channel, StreamSubscription<ChannelReadEvent> events});

class _TrackedChannel {
  final String eventName;
  String? name;
  void Function(Map<String, dynamic>)? onEvent;
  PrivateChannel? channel;
  StreamSubscription<ChannelReadEvent>? events;

  _TrackedChannel(this.eventName);
}

class RecordLocationBodyModel {
  String? latitude;
  String? longitude;
  String? location;

  RecordLocationBodyModel({this.latitude, this.longitude, this.location});
}

// SUMMARY
// Owns the app's single socket and its backed-off redial. On it rides the rider-location feed, with
// the list of fixes each message carries, each trip's six status channels and, while a customer is signed in, the notification and chat channels,
// all rebound on a new client after a reconnect or resume. Hands each trip status event to the ride's
// single status-apply step.
