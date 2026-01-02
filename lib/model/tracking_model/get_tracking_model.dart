class GetTrackingModel {
  int? status;
  int? errorCode;
  List<GetTracking>? data;

  GetTrackingModel({
     this.status,
     this.errorCode,
     this.data,
  });

  factory GetTrackingModel.fromJson(Map<String, dynamic> json) => GetTrackingModel(
    status: json["status"],
    errorCode: json["errorCode"],
    data: List<GetTracking>.from(json["data"].map((x) => GetTracking.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "data": List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class GetTracking {
  int? id;
  String? phone;
  String? name;
  String? email;
  String? houseNo;
  String? address;
  String? city;
  String? state;
  String? country;
  String? pincode;
  String? productDetails;
  String? paymentId;
  String? razorpayOrderId;
  String? paymentStatus;
  String? totalAmount;
  DateTime? createdAt;
  DateTime? updatedAt;
  AdditionalOrderDetails? additionalOrderDetails;

  GetTracking({
     this.id,
     this.phone,
     this.name,
     this.email,
     this.houseNo,
     this.address,
     this.city,
     this.state,
     this.country,
     this.pincode,
     this.productDetails,
     this.paymentId,
     this.razorpayOrderId,
     this.paymentStatus,
     this.totalAmount,
     this.createdAt,
     this.updatedAt,
     this.additionalOrderDetails,
  });

  factory GetTracking.fromJson(Map<String, dynamic> json) => GetTracking(
    id: json["id"],
    phone: json["phone"].toString(),
    name: json["name"].toString(),
    email: json["email"].toString(),
    houseNo: json["house_no"].toString(),
    address: json["address"].toString(),
    city: json["city"].toString(),
    state: json["state"].toString(),
    country: json["country"].toString(),
    pincode: json["pincode"].toString(),
    productDetails: json["product_details"].toString(),
    paymentId: json["payment_id"].toString(),
    razorpayOrderId: json["razorpay_order_id"].toString(),
    paymentStatus: json["payment_status"].toString(),
    totalAmount: json["total_amount"].toString(),
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    additionalOrderDetails: json["additional_order_details"] == null ? null : AdditionalOrderDetails.fromJson(json["additional_order_details"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "phone": phone,
    "name": name,
    "email": email,
    "house_no": houseNo,
    "address": address,
    "city": city,
    "state": state,
    "country": country,
    "pincode": pincode,
    "product_details": productDetails,
    "payment_id": paymentId,
    "razorpay_order_id": razorpayOrderId,
    "payment_status": paymentStatus,
    "total_amount": totalAmount,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "additional_order_details": additionalOrderDetails?.toJson(),
  };
}

class AdditionalOrderDetails {
  int? id;
  int? additionalRazorpayId;
  String? orderId;
  String? shippingId;
  String? awbCode;
  String? courierName;
  String? courierCompanyId;
  String? assignedDateTime;
  String? labelUrl;
  String? manifestUrl;
  String? pickupTokenNumber;
  String? routingCode;
  String? pickupScheduledDate;
  String? etd;
  String? weight;
  String? dimension;
  String? status;
  String? createdAt;
  String? updatedAt;

  AdditionalOrderDetails({
     this.id,
     this.additionalRazorpayId,
     this.orderId,
     this.shippingId,
     this.awbCode,
     this.courierName,
     this.courierCompanyId,
     this.assignedDateTime,
     this.labelUrl,
     this.manifestUrl,
     this.pickupTokenNumber,
     this.routingCode,
     this.pickupScheduledDate,
     this.etd,
     this.weight,
     this.dimension,
     this.status,
     this.createdAt,
     this.updatedAt,
  });

  factory AdditionalOrderDetails.fromJson(Map<String, dynamic> json) => AdditionalOrderDetails(
    id: json["id"],
    additionalRazorpayId: json["additional_razorpay_id"],
    orderId: json["order_id"].toString(),
    shippingId: json["shipping_id"].toString(),
    awbCode: json["awb_code"].toString(),
    courierName: json["courier_name"].toString(),
    courierCompanyId: json["courier_company_id"].toString(),
    assignedDateTime: json["assigned_date_time"].toString(),
    labelUrl: json["label_url"].toString(),
    manifestUrl: json["manifest_url"].toString(),
    pickupTokenNumber: json["pickup_token_number"].toString(),
    routingCode: json["routing_code"].toString(),
    pickupScheduledDate: json["pickup_scheduled_date"].toString(),
    etd: json["etd"].toString(),
    weight: json["weight"].toString(),
    dimension: json["dimension"].toString(),
    status: json["status"].toString(),
    createdAt: json["created_at"].toString(),
    updatedAt: json["updated_at"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "additional_razorpay_id": additionalRazorpayId,
    "order_id": orderId,
    "shipping_id": shippingId,
    "awb_code": awbCode,
    "courier_name": courierName,
    "courier_company_id": courierCompanyId,
    "assigned_date_time": assignedDateTime,
    "label_url": labelUrl,
    "manifest_url": manifestUrl,
    "pickup_token_number": pickupTokenNumber,
    "routing_code": routingCode,
    "pickup_scheduled_date": pickupScheduledDate,
    "etd": etd,
    "weight": weight,
    "dimension": dimension,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}
