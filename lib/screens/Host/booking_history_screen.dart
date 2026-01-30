import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rent_home/constants.dart';
import 'package:rent_home/controller/host_controller.dart';
import 'package:rent_home/models/booking_history_response_model.dart';
import 'package:rent_home/models/host_booking_history_model.dart';
// import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  @override
  final controller = Get.find<HostController>();

  void initState() {
    super.initState();
    controller.getHostBookingHistory();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () {
          if (controller.hostBookingHistoryResponse.value == null) {
            return const Center(child: CircularProgressIndicator());
          } else if (controller
              .hostBookingHistoryResponse.value!.data!.isEmpty) {
            return const Center(child: Text("No Booking History"));
          } else {
            return ListView.builder(
              itemCount:
                  controller.hostBookingHistoryResponse.value!.data!.length,
              itemBuilder: (context, index) {
                final booking =
                    controller.hostBookingHistoryResponse.value!.data![index];
                return GestureDetector(
                  onTap: () {
                    // Handle tap event
                  },
                  child: _buildCard(booking, controller),
                );
              },
            );
          }
        },
      ),
    );
  }
}
// Add this dependency

void _buildReviewDialog(BuildContext context, HostBookingHistory booking,
    HostController controller) {
  String title = '';
  int rating = 0;
  String description = '';

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Give Review"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title input

            const SizedBox(height: 10),

            // Rating bar
            const Text("Rate user experience"),
            const SizedBox(height: 10),
            RatingBar.builder(
              initialRating: 0,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: false,
              itemCount: 5,
              itemSize: 50.0,
              itemBuilder: (context, _) => const Icon(
                Icons.star,
                color: Colors.amber,
              ),
              onRatingUpdate: (value) {
                rating = value.toInt();
              },
            ),
            const SizedBox(height: 20),

            // Description input
            TextField(
              decoration: const InputDecoration(
                  hintText: "Enter your review", border: OutlineInputBorder()),
              maxLines: 3,
              onChanged: (value) {
                description = value;
              },
            ),
            const SizedBox(height: 10),

            // Submit button
            ElevatedButton(
              onPressed: () async {
                // Handle review submission with title, rating, and description
                if (rating > 0 && description.isNotEmpty) {
                  // Example: Process the review data
                  await controller.addUserReview(
                      rating, booking.bookId, description, "Host review");
                  Navigator.of(context).pop();
                } else {
                  // Show error or prompt for missing fields
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor: kprimaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              child: const Text("Submit"),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildCard(HostBookingHistory booking, HostController controller) {
  return Container(
    margin: const EdgeInsets.all(8.0),
    padding: const EdgeInsets.all(16.0),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8.0),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.2),
          spreadRadius: 2,
          blurRadius: 5,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Booking ID: ${booking.bookId}",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          "Invoice: ${booking.bookInvoice}",
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Price: Rs.${booking.bookPrice}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kprimaryColor,
              ),
            ),
            const SizedBox(width: 20),
            Text(
              "Status: ${booking.bookingStatusBsTitle}",
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.normal,
                  color: Colors.grey),
            ),
          ],
        ),
        Text(
          "Payment Method: ${booking.bookIsCod ? "Cash on Delivery" : "Online Payment"}",
          style: const TextStyle(
              fontSize: 16, color: Colors.black54, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          decoration: BoxDecoration(
            color: kprimaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    booking.userDetailsUserFullName ?? "Unknown User",
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                "From: ${booking.bookDetailsBtBookFrom}",
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "To: ${booking.bookDetailsBtBookTo}",
                    style: const TextStyle(fontSize: 16),
                  ),
                  Text("Contact: ${booking.userDetailsUserPnumber}"),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        const Divider(),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton(
                onPressed: () {
                  _buildReviewDialog(Get.context!, booking, controller);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kprimaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: Text("Give Review")),
            Text(
              "Booking Date: ${booking.bookAddedAt?.day}/${booking.bookAddedAt?.month}/${booking.bookAddedAt?.year}",
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ],
    ),
  );
}
