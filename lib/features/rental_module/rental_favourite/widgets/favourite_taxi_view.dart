import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_vendor_model.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:flutter/material.dart';

class FavouriteTaxiView extends StatefulWidget {
  final List<VehicleModel?>? vehicles;
  final List<TaxiVendorModel?>? providers;
  final bool isProvider;
  final EdgeInsetsGeometry padding;
  final bool isScrollable;
  final int shimmerLength;
  final String? noDataText;
  const FavouriteTaxiView({super.key, required this.providers, required this.vehicles, required this.isProvider, this.isScrollable = false,
    this.shimmerLength = 20, this.padding = const EdgeInsets.all(Dimensions.paddingSizeDefault), this.noDataText});

  @override
  State<FavouriteTaxiView> createState() => _FavouriteTaxiViewState();
}

class _FavouriteTaxiViewState extends State<FavouriteTaxiView> {
  @override
  Widget build(BuildContext context) {
    return const SizedBox();
  }
}


