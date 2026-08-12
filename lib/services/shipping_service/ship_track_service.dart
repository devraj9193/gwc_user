import '../../repository/shipping_repository/ship_track_repo.dart';

class ShipTrackService{
  final ShipTrackRepository repository;

  ShipTrackService({required this.repository}) : assert(repository != null);

  Future getShipRocketTokenService(String email, String password) async{
    return await repository.getShiprockeTokenRepo(email, password);
  }

  Future shipRocketChkServiceAbilityService(String userPinCode) async{
    return await repository.shipRocketChkServiceAbilityRepo(userPinCode);
  }

  Future getUserProfileService(String awbNumber) async{
    return await repository.getTrackingDetailsRepo(awbNumber);
  }

  Future getShoppingDetailsListService() async{
    return await repository.getShoppingDetailsListRepo();
  }

  Future sendShippingApproveStatusService(String approveStatus, {String? selectedDate,String? days,}) async{
    return await repository.sendSippingApproveStatusRepo(approveStatus, selectedDate!,days ?? '');
  }

  Future getUserAddressService() async{
    return await repository.getUserAddressRepo();
  }

  Future sendUserAddressService(Map details) async{
    return await repository.sendUserAddressRepo(details);
  }

}