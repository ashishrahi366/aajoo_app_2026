import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:ionicons/ionicons.dart';
import 'package:rent_home/controller/host_controller.dart';
import 'package:rent_home/screens/Host/chat_page.dart';
import 'package:rent_home/screens/Host/view_ongoing_booking_page.dart';
import 'package:rent_home/service/device_service.dart';
import 'package:shimmer/shimmer.dart';

import '../../constants.dart';
import '../../widgets/categories.dart';
import '../../widgets/home_appbar.dart';
import '../../widgets/hotel_card.dart';
import '../../widgets/quote_widget.dart';

class HostHomeScreen extends StatefulWidget {
  const HostHomeScreen({super.key});

  @override
  State<HostHomeScreen> createState() => _HostHomeScreenState();
}

class _HostHomeScreenState extends State<HostHomeScreen> {
  final hostController = Get.find<HostController>();

  List<String> imageUrls = [
    "https://dynamic-media-cdn.tripadvisor.com/media/photo-o/22/a1/9c/80/essentia-luxury-hotel.jpg?w=1200&h=-1&s=1",
    "https://dynamic-media-cdn.tripadvisor.com/media/photo-o/0f/17/09/c9/caption.jpg?w=700&h=-1&s=1",
    "https://media-cdn.tripadvisor.com/media/photo-s/10/da/a5/12/deluxe-room.jpg",
  ];

  @override
  void initState() {
    super.initState();
    hostController.getTransactionHistory();
    hostController.getHostOngoing(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kscaffoldColor,
      floatingActionButton: IconButton(
        onPressed: () async {
          DeviceService.launchWhatsapp(
            phoneNumber: '+919317236254',
            message: 'Hello, I need assistance with my booking.',
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: kprimaryColor,
          shape: const CircleBorder(),
          padding: const EdgeInsets.all(10),
          foregroundColor: Colors.white,
        ),
        icon: const Icon(
          Icons.support_agent_rounded,
          size: 40,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const QuoteWidget(),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Ongoing Bookings",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text("See all"),
                    ),
                  ],
                ),
                Obx(() {
                  if (hostController.loading.value) {
                    return Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        height: 150,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: 6,
                          itemBuilder: (context, index) {
                            return Container(
                              width: 150,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(10),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }

                  var ongoingBookings =
                      hostController.HostOngoingResponse.value?.data.bookings ??
                          [];

                  if (ongoingBookings.isEmpty) {
                    return Center(
                        child: Container(
                            alignment: Alignment.center,
                            constraints: const BoxConstraints(minHeight: 150),
                            child: Column(
                              children: [
                                Icon(
                                  Iconsax.activity4,
                                  size: 30,
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                Text("No Ongoing Bookings"),
                              ],
                            )));
                  }

                  return SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: ongoingBookings.length,
                      itemBuilder: (context, index) {
                        final booking = ongoingBookings[index];
                        return GestureDetector(
                          onTap: () {
                            Get.to(
                                () => ViewOngoingBookingPage(booking: booking));
                          },
                          child: HotelCard(
                            imageUrl: imageUrls[index % 3],
                            roomNumber: booking?.bookId.toString() ?? "",
                            bookedTill: booking?.userDetailsUserFullName ?? "",
                            from: booking.bookDetailsBtBookFrom,
                            to: booking.bookDetailsBtBookTo,
                            status: booking.bookingStatusBsTitle,
                          ),
                        );
                      },
                    ),
                  );
                }),
                const SizedBox(height: 20),
                // const Categories(),
                // const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Recent Transactions",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // TextButton(
                    //   onPressed: () {},
                    //   child: const Text("See all"),
                    // ),
                  ],
                ),
                const SizedBox(height: 10),
                Obx(() {
                  if (hostController.loading.value) {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 3,
                      itemBuilder: (context, index) {
                        return Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              title: Container(
                                width: 100,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              subtitle: Container(
                                width: 100,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }

                  var transactions =
                      hostController.transactionHistoryResponse.value?.data ??
                          [];

                  if (transactions.isEmpty) {
                    return const Center(
                        child: SizedBox(
                      height: 200,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Iconsax.empty_wallet4),
                          Text("No Recent Transactions"),
                        ],
                      ),
                    ));
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final transaction = transactions[index];
                      final date = transaction.payAddedAt;
                      final formatDate =
                          "${date.day}/${date.month}/${date.year}";

                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          tileColor: kcontentColor,
                          leading: CircleAvatar(
                            backgroundColor: Colors.green,
                            child: const Icon(
                              Ionicons.checkmark_done,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            transaction.payInvoice,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text("Amount: ₹${transaction.payAmount}"),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                transaction.paymentStatusBsTitle,
                                style: TextStyle(
                                  color:
                                      transaction.paymentStatusBsTitle == "Paid"
                                          ? Colors.green
                                          : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                formatDate,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
