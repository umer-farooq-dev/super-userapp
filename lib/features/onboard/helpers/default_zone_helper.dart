import 'package:get/get.dart';
import 'package:sixam_mart/common/enums/data_source_enum.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart/features/location/controllers/location_controller.dart';
import 'package:sixam_mart/features/location/domain/models/zone_response_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/auth_helper.dart';

class DefaultZoneHelper {
  static const String _defaultLat = '12.3714';
  static const String _defaultLng = '-1.5197';
  static const String _defaultAddress = 'Ouagadougou, Burkina Faso';

  /// Ensures a valid guest/user session, active zone, and active module so the
  /// user can jump directly from the Video Intro into the TikTok Main Feed
  /// without being blocked by a mandatory map picker.
  static Future<void> ensureReadyForFeed() async {
    if (!AuthHelper.isLoggedIn() && AuthHelper.getGuestId().isEmpty) {
      await Get.find<AuthController>().guestLogin();
    }

    AddressModel? existing = AddressHelper.getUserAddressFromSharedPref();
    if (existing == null || existing.zoneIds == null || existing.zoneIds!.isEmpty) {
      List<int> zoneIds = <int>[1];
      List<ZoneData> zoneData = <ZoneData>[];
      try {
        if (Get.isRegistered<LocationController>()) {
          final ZoneResponseModel res = await Get.find<LocationController>().getZone(
            _defaultLat,
            _defaultLng,
            false,
          );
          if (res.isSuccess && res.zoneIds.isNotEmpty) {
            zoneIds = res.zoneIds;
            zoneData = res.zoneData;
          }
        }
      } catch (_) {}

      final AddressModel fallback = AddressModel(
        addressType: 'others',
        address: _defaultAddress,
        latitude: _defaultLat,
        longitude: _defaultLng,
        zoneId: zoneIds.first,
        zoneIds: zoneIds,
        zoneData: zoneData,
      );
      await AddressHelper.saveUserAddressInSharedPref(fallback);
    }

    if (Get.isRegistered<SplashController>()) {
      final SplashController splash = Get.find<SplashController>();
      if (splash.module == null) {
        await splash.getModules(dataSource: DataSourceEnum.client);
        if (splash.moduleList != null && splash.moduleList!.isNotEmpty) {
          await splash.setModule(splash.moduleList!.first);
        }
      }
    }
  }
}
