import 'dart:async';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sixam_mart/common/enums/data_source_enum.dart';
import 'package:sixam_mart/features/flash_sale/domain/models/flash_sale_model.dart';
import 'package:sixam_mart/features/flash_sale/domain/models/product_flash_sale.dart';
import 'package:sixam_mart/features/flash_sale/domain/services/flash_sale_service_interface.dart';

class FlashSaleController extends GetxController implements GetxService {
  final FlashSaleServiceInterface flashSaleServiceInterface;
  FlashSaleController({required this.flashSaleServiceInterface});

  Duration? _duration;
  Duration? get duration => _duration;
  
  Timer? _timer;
  
  FlashSaleModel? _flashSaleModel;
  FlashSaleModel? get flashSaleModel => _flashSaleModel;
  
  int _pageIndex = 1;
  int get pageIndex => _pageIndex;
  
  ProductFlashSale? _productFlashSale;
  ProductFlashSale? get productFlashSale => _productFlashSale;

  void setEmptyFlashSale({bool fromModule = false}) {
    if(fromModule) {
      _flashSaleModel = null;
      _timer?.cancel();
      _timer = null;
      _duration = null;
      update();
    }
  }

  Future<void> getFlashSale(bool reload, bool notify, {DataSourceEnum dataSource = DataSourceEnum.local, bool fromRecall = false}) async {
    if(_flashSaleModel == null || reload && !fromRecall) {
      _flashSaleModel = null;
    }
    if(notify) {
      update();
    }
    if(_flashSaleModel == null || reload || fromRecall) {
      FlashSaleModel? flashSaleModel;
      if(dataSource == DataSourceEnum.local) {
        flashSaleModel = await flashSaleServiceInterface.getFlashSale(DataSourceEnum.local);
        _prepareFlashModel(flashSaleModel);
        getFlashSale(false, notify, dataSource: DataSourceEnum.client, fromRecall: true);
      } else {
        flashSaleModel = await flashSaleServiceInterface.getFlashSale(DataSourceEnum.client);
        _prepareFlashModel(flashSaleModel);
      }

    }
  }

  void _prepareFlashModel(FlashSaleModel? flashSaleModel) {
    if (flashSaleModel != null) {
      _flashSaleModel = flashSaleModel;
      if(_flashSaleModel?.endDate != null) {
        _startCountdown(_flashSaleModel!.endDate!);
      }
    }
    update();
  }

  Future<void> getFlashSaleWithId(int offset, bool reload, int id) async {
    if(reload) {
      _productFlashSale = null;
      update();
    }
    ProductFlashSale? productFlashSale = await flashSaleServiceInterface.getFlashSaleWithId(id, offset);
    if (productFlashSale != null) {

      if(offset == 1){
        _productFlashSale = productFlashSale;
      } else {
        _productFlashSale!.totalSize = productFlashSale.totalSize;
        _productFlashSale!.offset = productFlashSale.offset;
        _productFlashSale!.flashSale = productFlashSale.flashSale;
        _productFlashSale!.products!.addAll(productFlashSale.products!);
      }

      if(_productFlashSale!.flashSale!.endDate != null) {
        _startCountdown(_productFlashSale!.flashSale!.endDate!);
      }
      update();
    }
  }

  void _startCountdown(String endDate) {
    DateTime endTime = DateFormat('yyyy-MM-ddTHH:mm:ss.SSS').parse(endDate, true).toLocal();
    _duration = endTime.difference(DateTime.now());
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _duration = _duration! - const Duration(seconds: 1);
      if(_duration!.inSeconds > 1) {
        update(['flash_sale_timer']);
        return;
      }
      // Sections hide once inSeconds <= 1, so the last ticks must reach every builder.
      if(_duration!.inSeconds <= 0) {
        timer.cancel();
      }
      update();
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

}

// SUMMARY
// Holds the home flash sale, the paginated flash sale details and the shared countdown.
// The countdown ticks only the 'flash_sale_timer' builders and stops once the sale ends.