import 'package:get/get.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_favourite/domain/services/taxi_favourite_service_interface.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_vendor_model.dart';

class TaxiFavouriteController extends GetxController implements GetxService {
  final TaxiFavouriteServiceInterface taxiFavouriteServiceInterface;

  TaxiFavouriteController({required this.taxiFavouriteServiceInterface});
  List<VehicleModel>? _wishVehicleList;
  List<VehicleModel?>? get wishVehicleList => _wishVehicleList;

  List<TaxiVendorModel?>? _wishProviderList;
  List<TaxiVendorModel?>? get wishProviderList => _wishProviderList;

  Future<void> getFavouriteTaxiList() async {}
}