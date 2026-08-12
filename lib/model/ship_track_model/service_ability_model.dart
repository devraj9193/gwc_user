class AvailableCouriersModel {
  int? status;
  int? errorCode;
  Data? data;

  AvailableCouriersModel({this.status, this.errorCode, this.data});

  AvailableCouriersModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  Couriers? data;

  Data({this.data});

  Data.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? Couriers.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}
class Couriers {
  List<AvailableCourierCompanies>? availableCourierCompanies;

  Couriers(
      {this.availableCourierCompanies});

  Couriers.fromJson(Map<String, dynamic> json) {
    if (json['available_courier_companies'] != null) {
      availableCourierCompanies = <AvailableCourierCompanies>[];
      json['available_courier_companies'].forEach((v) {
        availableCourierCompanies!
            .add(AvailableCourierCompanies.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (availableCourierCompanies != null) {
      data['available_courier_companies'] =
          availableCourierCompanies!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class AvailableCourierCompanies {
  // int? attemptSpeed;
  // int? nDRReattempt;
  // int? rADPendency;
  // int? rTOWOAttempt;
  // int? sLAAdherence;
  // int? sLABreach;
  // String? airMaxWeight;
  // int? apiEdd;
  // int? assuredAmount;
  // Null? baseCourierId;
  // String? baseWeight;
  // int? blocked;
  // String? callBeforeDelivery;
  // double? chargeWeight;
  // String? city;
  // int? cod;
  // int? codCharges;
  // int? codMultiplier;
  // String? cost;
  // int? courierCompanyId;
  String? courierName;
  // String? courierType;
  // int? coverageCharges;
  // String? cutoffTime;
  // String? deliveryBoyContact;
  // double? deliveryPerformance;
  // String? description;
  // String? edd;
  // EddFallback? eddFallback;
  // int? entryTax;
  String? estimatedDeliveryDays;
  // String? etd;
  // int? etdHours;
  // int? formatId;
  // int? freightCharge;
  // int? id;
  // int? isCustomRate;
  // bool? isHyperlocal;
  // int? isInternational;
  // bool? isRtoAddressAvailable;
  // bool? isSurface;
  // int? localRegion;
  // int? metro;
  // double? minWeight;
  // int? mode;
  // int? newEdd;
  // bool? odablock;
  // int? otherCharges;
  // String? others;
  // String? pickupAvailability;
  // double? pickupPerformance;
  // String? pickupPriority;
  // int? pickupSupressHours;
  // String? podAvailable;
  // String? postcode;
  // int? qcCourier;
  // String? rank;
  // int? rate;
  // double? rating;
  // String? realtimeTracking;
  // String? reason;
  // int? region;
  // int? rtoCharges;
  // double? rtoPerformance;
  // int? secondsLeftForPickup;
  // bool? secureShipmentDisabled;
  // int? shipType;
  // String? state;
  // String? suppressDate;
  // String? suppressText;
  // SuppressionDates? suppressionDates;
  // String? surfaceMaxWeight;
  // double? trackingPerformance;
  // Null? volumetricMaxWeight;
  // double? weightCases;
  // String? zone;

  AvailableCourierCompanies(
      {
      //   this.attemptSpeed,
      // this.nDRReattempt,
      // this.rADPendency,
      // this.rTOWOAttempt,
      // this.sLAAdherence,
      // this.sLABreach,
      // this.airMaxWeight,
      // this.apiEdd,
      // this.assuredAmount,
      // this.baseCourierId,
      // this.baseWeight,
      // this.blocked,
      // this.callBeforeDelivery,
      // this.chargeWeight,
      // this.city,
      // this.cod,
      // this.codCharges,
      // this.codMultiplier,
      // this.cost,
      // this.courierCompanyId,
      this.courierName,
      // this.courierType,
      // this.coverageCharges,
      // this.cutoffTime,
      // this.deliveryBoyContact,
      // this.deliveryPerformance,
      // this.description,
      // this.edd,
      // this.eddFallback,
      // this.entryTax,
      this.estimatedDeliveryDays,
      // this.etd,
      // this.etdHours,
      // this.formatId,
      // this.freightCharge,
      // this.id,
      // this.isCustomRate,
      // this.isHyperlocal,
      // this.isInternational,
      // this.isRtoAddressAvailable,
      // this.isSurface,
      // this.localRegion,
      // this.metro,
      // this.minWeight,
      // this.mode,
      // this.newEdd,
      // this.odablock,
      // this.otherCharges,
      // this.others,
      // this.pickupAvailability,
      // this.pickupPerformance,
      // this.pickupPriority,
      // this.pickupSupressHours,
      // this.podAvailable,
      // this.postcode,
      // this.qcCourier,
      // this.rank,
      // this.rate,
      // this.rating,
      // this.realtimeTracking,
      // this.reason,
      // this.region,
      // this.rtoCharges,
      // this.rtoPerformance,
      // this.secondsLeftForPickup,
      // this.secureShipmentDisabled,
      // this.shipType,
      // this.state,
      // this.suppressDate,
      // this.suppressText,
      // this.suppressionDates,
      // this.surfaceMaxWeight,
      // this.trackingPerformance,
      // this.volumetricMaxWeight,
      // this.weightCases,
      // this.zone
      });

  AvailableCourierCompanies.fromJson(Map<String, dynamic> json) {
    // attemptSpeed = json['Attempt_Speed'];
    // nDRReattempt = json['NDR_Reattempt'];
    // rADPendency = json['RAD_Pendency'];
    // rTOWOAttempt = json['RTO w/o_Attempt'];
    // sLAAdherence = json['SLA_Adherence'];
    // sLABreach = json['SLA_Breach'];
    // airMaxWeight = json['air_max_weight'];
    // apiEdd = json['api_edd'];
    // assuredAmount = json['assured_amount'];
    // baseCourierId = json['base_courier_id'];
    // baseWeight = json['base_weight'];
    // blocked = json['blocked'];
    // callBeforeDelivery = json['call_before_delivery'];
    // chargeWeight = json['charge_weight'];
    // city = json['city'];
    // cod = json['cod'];
    // codCharges = json['cod_charges'];
    // codMultiplier = json['cod_multiplier'];
    // cost = json['cost'];
    // courierCompanyId = json['courier_company_id'];
    courierName = json['courier_name'].toString();
    // courierType = json['courier_type'];
    // coverageCharges = json['coverage_charges'];
    // cutoffTime = json['cutoff_time'];
    // deliveryBoyContact = json['delivery_boy_contact'];
    // deliveryPerformance = json['delivery_performance'];
    // description = json['description'];
    // edd = json['edd'];
    // eddFallback = json['edd_fallback'] != null
    //     ? EddFallback.fromJson(json['edd_fallback'])
    //     : null;
    // entryTax = json['entry_tax'];
    estimatedDeliveryDays = json['estimated_delivery_days'].toString();
    // etd = json['etd'];
    // etdHours = json['etd_hours'];
    // formatId = json['format_id'];
    // freightCharge = json['freight_charge'];
    // id = json['id'];
    // isCustomRate = json['is_custom_rate'];
    // isHyperlocal = json['is_hyperlocal'];
    // isInternational = json['is_international'];
    // isRtoAddressAvailable = json['is_rto_address_available'];
    // isSurface = json['is_surface'];
    // localRegion = json['local_region'];
    // metro = json['metro'];
    // minWeight = json['min_weight'];
    // mode = json['mode'];
    // newEdd = json['new_edd'];
    // odablock = json['odablock'];
    // otherCharges = json['other_charges'];
    // others = json['others'];
    // pickupAvailability = json['pickup_availability'];
    // pickupPerformance = json['pickup_performance'];
    // pickupPriority = json['pickup_priority'];
    // pickupSupressHours = json['pickup_supress_hours'];
    // podAvailable = json['pod_available'];
    // postcode = json['postcode'];
    // qcCourier = json['qc_courier'];
    // rank = json['rank'];
    // rate = json['rate'];
    // rating = json['rating'];
    // realtimeTracking = json['realtime_tracking'];
    // reason = json['reason'];
    // region = json['region'];
    // rtoCharges = json['rto_charges'];
    // rtoPerformance = json['rto_performance'];
    // secondsLeftForPickup = json['seconds_left_for_pickup'];
    // secureShipmentDisabled = json['secure_shipment_disabled'];
    // shipType = json['ship_type'];
    // state = json['state'];
    // suppressDate = json['suppress_date'];
    // suppressText = json['suppress_text'];
    // suppressionDates = json['suppression_dates'] != null
    //     ? SuppressionDates.fromJson(json['suppression_dates'])
    //     : null;
    // surfaceMaxWeight = json['surface_max_weight'];
    // trackingPerformance = json['tracking_performance'];
    // volumetricMaxWeight = json['volumetric_max_weight'];
    // weightCases = json['weight_cases'];
    // zone = json['zone'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    // data['Attempt_Speed'] = attemptSpeed;
    // data['NDR_Reattempt'] = nDRReattempt;
    // data['RAD_Pendency'] = rADPendency;
    // data['RTO w/o_Attempt'] = rTOWOAttempt;
    // data['SLA_Adherence'] = sLAAdherence;
    // data['SLA_Breach'] = sLABreach;
    // data['air_max_weight'] = airMaxWeight;
    // data['api_edd'] = apiEdd;
    // data['assured_amount'] = assuredAmount;
    // data['base_courier_id'] = baseCourierId;
    // data['base_weight'] = baseWeight;
    // data['blocked'] = blocked;
    // data['call_before_delivery'] = callBeforeDelivery;
    // data['charge_weight'] = chargeWeight;
    // data['city'] = city;
    // data['cod'] = cod;
    // data['cod_charges'] = codCharges;
    // data['cod_multiplier'] = codMultiplier;
    // data['cost'] = cost;
    // data['courier_company_id'] = courierCompanyId;
    data['courier_name'] = courierName;
    // data['courier_type'] = courierType;
    // data['coverage_charges'] = coverageCharges;
    // data['cutoff_time'] = cutoffTime;
    // data['delivery_boy_contact'] = deliveryBoyContact;
    // data['delivery_performance'] = deliveryPerformance;
    // data['description'] = description;
    // data['edd'] = edd;
    // if (eddFallback != null) {
    //   data['edd_fallback'] = eddFallback!.toJson();
    // }
    // data['entry_tax'] = entryTax;
    data['estimated_delivery_days'] = estimatedDeliveryDays;
    // data['etd'] = etd;
    // data['etd_hours'] = etdHours;
    // data['format_id'] = formatId;
    // data['freight_charge'] = freightCharge;
    // data['id'] = id;
    // data['is_custom_rate'] = isCustomRate;
    // data['is_hyperlocal'] = isHyperlocal;
    // data['is_international'] = isInternational;
    // data['is_rto_address_available'] = isRtoAddressAvailable;
    // data['is_surface'] = isSurface;
    // data['local_region'] = localRegion;
    // data['metro'] = metro;
    // data['min_weight'] = minWeight;
    // data['mode'] = mode;
    // data['new_edd'] = newEdd;
    // data['odablock'] = odablock;
    // data['other_charges'] = otherCharges;
    // data['others'] = others;
    // data['pickup_availability'] = pickupAvailability;
    // data['pickup_performance'] = pickupPerformance;
    // data['pickup_priority'] = pickupPriority;
    // data['pickup_supress_hours'] = pickupSupressHours;
    // data['pod_available'] = podAvailable;
    // data['postcode'] = postcode;
    // data['qc_courier'] = qcCourier;
    // data['rank'] = rank;
    // data['rate'] = rate;
    // data['rating'] = rating;
    // data['realtime_tracking'] = realtimeTracking;
    // data['reason'] = reason;
    // data['region'] = region;
    // data['rto_charges'] = rtoCharges;
    // data['rto_performance'] = rtoPerformance;
    // data['seconds_left_for_pickup'] = secondsLeftForPickup;
    // data['secure_shipment_disabled'] = secureShipmentDisabled;
    // data['ship_type'] = shipType;
    // data['state'] = state;
    // data['suppress_date'] = suppressDate;
    // data['suppress_text'] = suppressText;
    // if (suppressionDates != null) {
    //   data['suppression_dates'] = suppressionDates!.toJson();
    // }
    // data['surface_max_weight'] = surfaceMaxWeight;
    // data['tracking_performance'] = trackingPerformance;
    // data['volumetric_max_weight'] = volumetricMaxWeight;
    // data['weight_cases'] = weightCases;
    // data['zone'] = zone;
    return data;
  }
}