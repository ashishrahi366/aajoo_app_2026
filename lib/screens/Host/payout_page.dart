import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:rent_home/constants.dart';
import 'package:rent_home/controller/payout_controller.dart';

class PayoutPage extends StatelessWidget {
  const PayoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize PayoutController
    final PayoutController payoutController = Get.put(PayoutController());

    // Fetch payout list on page load
    payoutController.fetchPayoutList();

    return Scaffold(
      body: Obx(
        () => SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Plan Overview Card
                Card(
                  color: kcontentColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Basic Plan',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: kprimaryColor,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Free Listing on every Property',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        const SizedBox(height: 20),
                        payoutController.isLoading.value
                            ? const Center(child: CircularProgressIndicator())
                            : payoutController.isError.value
                                ? const Text(
                                    'Error loading data',
                                    style: TextStyle(
                                        color: Colors.red, fontSize: 16),
                                  )
                                : Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Monthly Bookings: ${payoutController.payoutListResponse.value?.data.payoutRequests.length ?? 0}',
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        'Total Earnings: ₹${payoutController.payoutListResponse.value?.data.hostTotalEarning ?? 0}',
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        'Amount Pending: ₹${payoutController.payoutListResponse.value?.data.earningLeft.toString() ?? 0}',
                                        style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ],
                                  ),
                        const SizedBox(height: 20),
                        // Progress Indicator for Earnings Goal
                        const Text(
                          'Earnings Goal Progress',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: payoutController.isLoading.value ||
                                  payoutController.isError.value
                              ? 0
                              : (payoutController.payoutListResponse.value?.data
                                          .hostTotalEarning ??
                                      0) /
                                  35000, // Assuming ₹35,000 as the goal
                          backgroundColor: Colors.grey[200],
                          color: kprimaryColor,
                          minHeight: 8,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${((payoutController.payoutListResponse.value?.data.hostTotalEarning ?? 0) / 35000 * 100).toStringAsFixed(0)}% of your ₹35,000 monthly goal',
                          style:
                              const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Payout Request Button
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      _showPayoutRequestBottomSheet(context, payoutController);
                    },
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            kprimaryColor,
                            kprimaryColor.withOpacity(0.8)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Container(
                        constraints:
                            const BoxConstraints(minWidth: 200, minHeight: 50),
                        alignment: Alignment.center,
                        child: const Text(
                          'Request Payout',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                // Payout History Section
                const Text(
                  'Payout History',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                payoutController.isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : payoutController.isError.value
                        ? const Text(
                            'Error loading payout history',
                            style:
                                TextStyle(color: kprimaryColor, fontSize: 16),
                          )
                        : payoutController.payoutListResponse.value?.data
                                    .payoutRequests.length ==
                                0
                            ? Container(
                                height: 200,
                                width: double.infinity,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Iconsax.empty_wallet4,
                                      size: 30,
                                    ),
                                    Text("No Payout History")
                                  ],
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: payoutController.payoutListResponse
                                        .value?.data.payoutRequests.length ??
                                    0,
                                itemBuilder: (context, index) {
                                  final payoutRequest = payoutController
                                      .payoutListResponse
                                      .value!
                                      .data
                                      .payoutRequests[index];
                                  return _buildPayoutHistoryTile(
                                    date: DateFormat('MMM dd, yyyy')
                                        .format(payoutRequest.createdAt),
                                    amount: '₹${payoutRequest.payReqAmount}',
                                    status: payoutRequest.payoutStatusBsTitle,
                                    context: context,
                                  );
                                },
                              ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPayoutHistoryTile({
    required String date,
    required String amount,
    required String status,
    required BuildContext context,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(Icons.monetization_on, color: kprimaryColor),
        title: Text(
          'Payout on $date',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'Status: $status',
          style: TextStyle(
            color: status.toLowerCase() == 'pending'
                ? Colors.orange
                : Colors.green,
          ),
        ),
        trailing: Text(
          amount,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showPayoutRequestBottomSheet(
      BuildContext context, PayoutController payoutController) {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController accountNumberController =
        TextEditingController();
    final TextEditingController accountIdController = TextEditingController();
    final TextEditingController ifscController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Request Payout',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Enter Amount (₹)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon:
                        Icon(Icons.currency_rupee, color: kprimaryColor),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Account Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: accountNumberController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Account Number',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon:
                        Icon(Icons.account_balance, color: kprimaryColor),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: accountIdController,
                  decoration: InputDecoration(
                    labelText: 'Account ID',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.perm_identity, color: kprimaryColor),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ifscController,
                  decoration: InputDecoration(
                    labelText: 'IFSC Code',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.code, color: kprimaryColor),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: payoutController.isLoading.value
                          ? null
                          : () async {
                              final amount =
                                  int.tryParse(amountController.text);
                              if (amount != null) {
                                final payoutData = {
                                  'amount': amount,
                                  'accountNumber': accountNumberController.text,
                                  'accountId': accountIdController.text,
                                  'accountIfsc': ifscController.text,
                                };
                                final success = await payoutController
                                    .createPayoutRequest(amount);
                                if (success) {
                                  Get.snackbar(
                                    'Success',
                                    'Payout request created successfully',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.green,
                                    colorText: Colors.white,
                                  );
                                  payoutController
                                      .fetchPayoutList(); // Refresh the payout list
                                  Navigator.pop(context);
                                } else {
                                  Get.snackbar(
                                    'Error',
                                    'Failed to create payout request',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white,
                                  );
                                }
                              } else {
                                Get.snackbar(
                                  'Error',
                                  'Please enter a valid amount',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              kprimaryColor,
                              kprimaryColor.withOpacity(0.8)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Container(
                          constraints: const BoxConstraints(
                              minWidth: 200, minHeight: 50),
                          alignment: Alignment.center,
                          child: payoutController.isLoading.value
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  'Confirm Payout',
                                  style: TextStyle(
                                      fontSize: 18, color: Colors.white),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}
