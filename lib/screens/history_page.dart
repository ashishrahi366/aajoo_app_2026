import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:rent_home/constants.dart';
import 'package:rent_home/controller/user_controller.dart';
import 'package:rent_home/models/booking_history_response_model.dart';
import 'package:rent_home/screens/history_description_page.dart';
import 'package:shimmer/shimmer.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final UserController userController = Get.put(UserController());
  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      userController.getUserHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            'History',
            style: TextStyle(
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
          backgroundColor: Theme.of(context).primaryColor,
          centerTitle: true,
          foregroundColor: Theme.of(context).scaffoldBackgroundColor,
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            userController.getUserHistory();
          },
          child: Obx(() {
            if (userController.isLoading.value) {
              //build shimmer
              return ListView.builder(
                itemBuilder: (context, index) {
                  return Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ));
                },
                itemCount: 5,
              );
            } else if (userController.isError.value) {
              return const Center(
                child: Text('Error fetching data'),
              );
            } else {
              final history = userController.bookingHistory.value;
              //sort history by date
              history?.data.sort((a, b) => (b.bookAddedAt as DateTime)
                  .compareTo(a.bookAddedAt as DateTime));

              print(history?.toJson());

              return ListView.builder(
                  itemCount: history?.data.length,
                  itemBuilder: (context, index) {
                    final booking = history!.data[index];
                    return BookingCard(
                      booking: booking,
                    );
                  });
            }
          }),
        ));
  }
}

class BookingCard extends StatefulWidget {
  const BookingCard({required this.booking, Key? key}) : super(key: key);

  final BookingHistoryData booking;

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  final TextEditingController _reviewController = TextEditingController();
  final UserController userController = Get.put(UserController());
  int rating = 0;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Property Name
              Text(
                "Booked on: ${DateFormat.yMMMMEEEEd().format(widget.booking.bookAddedAt! as DateTime)}",
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),

              Text(
                widget.booking.bookingPropertyPropertyName.toString(),
                style:
                    const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 4),

              // Address
              Text(
                widget.booking.bookingPropertyPropertyAddress.toString(),
                style: TextStyle(color: Colors.grey[700], fontSize: 16),
              ),
              // date of booking

              const Divider(),

              // Booking Dates
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "From: ${widget.booking.bookDetailsBtBookFrom}",
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    "To: ${widget.booking.bookDetailsBtBookTo}",
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              // amount paid
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(15)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Amount: Rs.${widget.booking.book_price}",
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(widget.booking.bookingStatusBsTitle.toString(),
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: widget.booking.bookingStatusBsTitle == "Paid"
                                ? Colors.green
                                : widget.booking.bookingStatusBsTitle ==
                                        "Booked"
                                    ? Colors.blue
                                    : widget.booking.bookingStatusBsTitle ==
                                            "Cancelled"
                                        ? Colors.red
                                        : Colors.orange)),
                  ],
                ),
              ),
              // Booking Status
              // Text(
              //   "Status: ${widget.booking.bookingStatusBsTitle}",
              //   style: const TextStyle(fontSize: 16, color: Colors.orange),
              // ),

              const SizedBox(height: 12),

              // Update Review Button
              Center(
                child: ElevatedButton(
                  onPressed: () => {
                    Get.to(() => HistoryDescriptionPage(
                          bookingData: widget.booking,
                          propertyId: widget.booking.bookPropId!,
                        ))
                  },
                  style: ElevatedButton.styleFrom(
                    fixedSize: const Size(double.maxFinite, 40),
                    backgroundColor: kprimaryColor,
                    foregroundColor: kcontentColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  // view Details
                  child: const Text(" View Details"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
