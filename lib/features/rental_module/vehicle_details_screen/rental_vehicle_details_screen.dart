

import 'package:flutter/material.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';

class RentalVehicleDetailsScreen extends StatefulWidget {
  final int? vehicleId;
  final VehicleModel? vehicleModel;
  final bool? fromSelectVehicleScreen;
  final bool openTripInfo;
  final int initialQuantity;
  const RentalVehicleDetailsScreen({super.key,
    required this.vehicleId, this.vehicleModel, this.fromSelectVehicleScreen = false, this.openTripInfo = false,
    this.initialQuantity = 1,
  });

  @override
  State<RentalVehicleDetailsScreen> createState() => _RentalVehicleDetailsScreenState();
}

class _RentalVehicleDetailsScreenState extends State<RentalVehicleDetailsScreen> {

  @override
  Widget build(BuildContext context) {

    return const SizedBox();
  }
}