import 'package:sixam_mart/features/favourite/controllers/favourite_controller.dart';
import 'package:sixam_mart/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/helper/zone_error_handler.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:get/get.dart';

class ApiChecker {
  static Future<void>? _sessionReset;

  static void checkApi(Response response, {bool getXSnackBar = false}) {
    if(response.statusCode == 401) {
      // Parallel requests expire together; one reset only, and late 401s from the old token are ignored briefly.
      _sessionReset ??= Get.find<AuthController>().clearSharedData(removeToken: false).then((value) {
        Get.find<FavouriteController>().removeFavourite();
        Get.offAllNamed(RouteHelper.getInitialRoute());
      }).whenComplete(() => Future.delayed(const Duration(seconds: 5), () => _sessionReset = null));
    // The saved address's zone can no longer serve the active module, so every
    // request from it fails identically. A snackbar alone left the customer on a
    // screen that could never load; the set-location screen is the only way out.
    // Sits beside the 401 branch because it is the same kind of failure — one the
    // app has to act on, not just report — and it shows the message itself.
    }else if(ZoneErrorHandler.isZoneUnavailable(response)) {
      ZoneErrorHandler.sendToSetLocation(response.statusText);
    }else {
      if(response.statusText != 'The guest id field is required.') {
        showCustomSnackBar(response.statusText, getXSnackBar: getXSnackBar);
      }
    }
  }
}

// SUMMARY
// Central handler for failed API responses. Resets an expired session once per expiry,
// sends the user to set-location when their zone can no longer serve the module, and
// shows the server's error message otherwise.
