class ReviewBodyModel {
  String? _productId;
  String? _deliveryManId;
  String? _comment;
  String? _rating;
  List<String>? _fileUpload;
  String? _orderId;
  bool _isStoreReview = false;

  ReviewBodyModel(
      {String? productId,
        String? deliveryManId,
        String? comment,
        String? rating,
        String? orderId,
        bool isStoreReview = false,
        List<String>? fileUpload}) {
    _productId = productId;
    _deliveryManId = deliveryManId;
    _comment = comment;
    _rating = rating;
    _orderId = orderId;
    _isStoreReview = isStoreReview;
    _fileUpload = fileUpload;
  }

  String? get productId => _productId;
  String? get deliveryManId => _deliveryManId;
  String? get comment => _comment;
  String? get orderId => _orderId;
  String? get rating => _rating;
  List<String>? get fileUpload => _fileUpload;

  ReviewBodyModel.fromJson(Map<String, dynamic> json) {
    _productId = json['item_id'];
    _deliveryManId = json['delivery_man_id'];
    _comment = json['comment'];
    _orderId = json['order_id'];
    _rating = json['rating'];
    _fileUpload = json['attachment'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    // A pharmacy order's review is for the store, so the item and delivery man keys do not apply.
    if(_isStoreReview) {
      data['order_id'] = _orderId;
      data['rating'] = _rating;
      data['comment'] = _comment;
      return data;
    }
    data['item_id'] = _productId;
    data['delivery_man_id'] = _deliveryManId;
    data['comment'] = _comment;
    data['order_id'] = _orderId;
    data['rating'] = _rating;
    data['attachment'] = _fileUpload;
    return data;
  }
}

// SUMMARY
// Body of a review request. Holds the rating, comment, order and the item or delivery man reviewed, and sends only
// the order, rating and comment for a pharmacy store review.
