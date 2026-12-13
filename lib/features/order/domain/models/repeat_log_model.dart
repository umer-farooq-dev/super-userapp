import 'package:sixam_mart/api/json_reader.dart';

class RepeatLogModel {
  String? repeatType;
  bool canCancel = false;
  List<RepeatLogOrder> orders = [];

  RepeatLogModel.fromJson(Map<String, dynamic> json) {
    repeatType = json['repeat_type'];
    canCancel = json['can_cancel'] == true || json['can_cancel'] == 1;
    if(json['orders'] is List) {
      orders = (json['orders'] as List).whereType<Map>().map((Map order) => RepeatLogOrder.fromJson(Map<String, dynamic>.from(order))).toList();
    }
  }
}

class RepeatLogOrder {
  int? id;
  String? displayId;
  String? group;
  String? orderStatus;
  DateTime? scheduleAt;
  bool isOverdue = false;

  RepeatLogOrder({this.id, this.displayId, this.group, this.orderStatus, this.scheduleAt});

  RepeatLogOrder.fromJson(Map<String, dynamic> json) {
    id = JsonReader.toInt(json['id']);
    displayId = json['display_id'];
    group = json['group'];
    orderStatus = json['order_status'];
    scheduleAt = DateTime.tryParse('${json['schedule_at']}');
    isOverdue = json['is_overdue'] == true || json['is_overdue'] == 1;
  }
}

// SUMMARY
// A repeat order series from the order details response: its repeat type, whether it can be canceled, and every order in it, each with its
// label, its group (ongoing, upcoming, completed or canceled), its status, its delivery date and whether it is overdue.
