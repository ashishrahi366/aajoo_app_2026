import 'package:get/get.dart';
import 'package:rent_home/models/payout_list_model.dart';
import 'package:rent_home/service/host_payout_service.dart';

class PayoutController extends GetxController{
  final _payoutService = HostPayoutService();
  Rx<PayoutListResponse?> payoutListResponse = PayoutListResponse(success: false, message: "", data: Data(hostTotalEarning: 0, earningLeft: 0, payoutRequests: [])).obs;
  RxBool isLoading = false.obs;
  RxBool isError = false.obs;

  Future<void> fetchPayoutList() async {
    isLoading.value = true;
    try {
      payoutListResponse.value = await _payoutService.getPayoutList();
      isError.value = false;
    } catch (e) {
      isError.value = true;
      print("Error in fetching payout list: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createPayoutRequest(int amount) async {
    isLoading.value = true;
    try {
      final response = await _payoutService.createPayoutRequest(amount);
      return response;
    } catch (e) {
      print("Error in creating payout request: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}