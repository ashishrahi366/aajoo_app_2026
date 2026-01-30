import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rent_home/constants.dart';
import 'package:rent_home/controller/new_property_controller.dart';
import 'package:rent_home/controller/user_controller.dart';
import 'package:rent_home/models/booking_history_response_model.dart';
import 'package:rent_home/screens/view_property_all_reviews_page.dart';
import 'package:rent_home/service/device_service.dart';
import 'package:shimmer/shimmer.dart';

class HistoryDescriptionPage extends StatefulWidget {
  const HistoryDescriptionPage({
    super.key,
    required this.bookingData,
    required this.propertyId,
  });

  final BookingHistoryData bookingData;
  final int propertyId;

  @override
  State<HistoryDescriptionPage> createState() => _HistoryDescriptionPageState();
}

class _HistoryDescriptionPageState extends State<HistoryDescriptionPage> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  final UserController userController = Get.put(UserController());
  final NewPropertyController propertyController =
      Get.put<NewPropertyController>(
    NewPropertyController(),
  );
  final reviewController = TextEditingController();
  double rating = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      userController.getProperty(widget.propertyId).then((_) {
        _moveCameraToProperty();
      });
    });
    propertyController.getPropertyReviews(widget.propertyId);
  }

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );

  Future<void> _moveCameraToProperty() async {
    if (_controller.isCompleted) {
      final controller = await _controller.future;
      final LatLng target = userController.propertyLocation.value;

      if (target.latitude != 0.0 && target.longitude != 0.0) {
        await controller.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: target, zoom: 16),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kscaffoldColor,
      appBar: AppBar(
        title: const Text('History Description'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Theme.of(context).scaffoldBackgroundColor,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            Get.offAllNamed("/home");
          },
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade500, width: 2),
                  ),
                  height: 300,
                  width: double.infinity,
                  child: Obx(
                    () => userController.isLoading.value
                        ? Center(
                            child: Shimmer.fromColors(
                              baseColor: Colors.grey[300]!,
                              highlightColor: Colors.grey[50]!,
                              child: Container(
                                height: double.infinity,
                                width: double.infinity,
                                color: Colors.grey[300],
                              ),
                            ),
                          )
                        : GoogleMap(
                            zoomControlsEnabled: false,
                            compassEnabled: false,
                            myLocationButtonEnabled: false,
                            myLocationEnabled: false,
                            mapType: MapType.normal,
                            markers: {
                              Marker(
                                markerId: const MarkerId('property'),
                                position: userController.propertyLocation.value,
                              ),
                            },
                            initialCameraPosition: _initialPosition,
                            onMapCreated: (GoogleMapController controller) {
                              if (!_controller.isCompleted) {
                                _controller.complete(controller);
                              }
                              _moveCameraToProperty();
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Obx(
                    () => userController.isLoading.value
                        ? Center(
                            child: Shimmer.fromColors(
                              baseColor: Colors.grey[300]!,
                              highlightColor: Colors.grey[50]!,
                              child: Container(
                                height: 300,
                                width: double.infinity,
                                color: Colors.grey[300],
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${userController.property.value?.data?.propertyName}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 30,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '📍 ${userController.property.value?.data?.propertyAddress}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Divider(
                                color: Colors.grey,
                                thickness: 1,
                              ),
                              _buildBookingData(widget.bookingData),
                              const Divider(
                                color: Colors.grey,
                                thickness: 1,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Rating and Reviews',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _buildReviewSection(),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
          Positioned(
            bottom: 10,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                width: MediaQuery.of(context).size.width - 32,
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        DeviceService.launchDialPad(userController
                                .property.value?.data?.propertyContact ??
                            "");
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: kcontentColor,
                          border: Border.all(color: kprimaryColor),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.phone,
                          size: 35,
                          color: kprimaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () async {
                        DeviceService.showMapOptions(
                            context,
                            userController.propertyLocation.value.latitude,
                            userController.propertyLocation.value.longitude);
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width - 100,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: kprimaryColor,
                          border: Border.all(color: kprimaryColor),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "Get Directions",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: kcontentColor,
                            fontSize: 24,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildReviewSection() {
    // show dialog to update or add review

    return Obx(
      () => propertyController.isLoading.value
          ? Center(
              child: Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[50]!,
                child: Container(
                  height: 100,
                  width: double.infinity,
                  color: Colors.grey[300],
                ),
              ),
            )
          : GestureDetector(
              onTap: () {
                Get.to(() =>
                    ViewPropertyAllReviewsPage(propertyId: widget.propertyId));
              },
              child: Column(
                children: [
                  Visibility(
                      visible: propertyController
                              .propertyReviewResponse.value.data?.myReview ==
                          null,
                      child: Container(
                        child: Column(
                          children: [
                            const SizedBox(height: 20),
                            const Text(
                              'Add Review',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 10),
                            RatingBar.builder(
                                initialRating: 2.0,
                                minRating: 1,
                                direction: Axis.horizontal,
                                allowHalfRating: true,
                                itemCount: 5,
                                itemSize: 30,
                                itemPadding:
                                    const EdgeInsets.symmetric(horizontal: 4.0),
                                itemBuilder: (context, _) {
                                  return const Icon(Icons.star,
                                      color: kprimaryColor);
                                },
                                onRatingUpdate: (rating) {
                                  print(rating);
                                  this.rating = rating;
                                }),
                            const SizedBox(height: 10),
                            TextField(
                              controller: reviewController,
                              decoration: const InputDecoration(
                                hintText: 'Write your review here...',
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 5,
                            ),
                            const SizedBox(height: 10),
                            Obx(
                              () => ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    backgroundColor: kprimaryColor,
                                    foregroundColor: kcontentColor,
                                    fixedSize:
                                        const Size(double.maxFinite, 50)),
                                onPressed: () {
                                  final reviewData = {
                                    "propertyId": widget.propertyId,
                                    "rating": rating,
                                    "description": reviewController.text ?? ""
                                  };
                                  userController
                                      .addReview(reviewData)
                                      .then((_) {
                                    propertyController
                                        .getPropertyReviews(widget.propertyId);
                                  });
                                },
                                child: userController.isLoading.value
                                    ? const CircularProgressIndicator(
                                        color: kcontentColor,
                                      )
                                    : Text('Submit Review'),
                              ),
                            ),
                            const SizedBox(
                              height: 30,
                            )
                          ],
                        ),
                      )),
                  Text(
                    "${propertyController.propertyReviewResponse.value.data?.averageRating?.substring(0, 3) ?? "0"} ★",
                    style: const TextStyle(
                        fontSize: 35,
                        fontWeight: FontWeight.bold,
                        color: kprimaryColor),
                  ),
                  const Text("Rating are from people who stayed here before"),
                  Column(
                    children: [
                      Column(
                        children: [5, 4, 3, 2, 1].map((rating) {
                          final count = propertyController
                                  .propertyReviewResponse
                                  .value
                                  .data
                                  ?.allRatings?["$rating"] ??
                              0;
                          final total = propertyController
                                  .propertyReviewResponse
                                  .value
                                  .data
                                  ?.reviews
                                  ?.length ??
                              1;
                          final percentage = (count / total) * 100;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              children: [
                                Text("$rating",
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Stack(
                                    children: [
                                      Container(
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                      ),
                                      Container(
                                        height: 10,
                                        width:
                                            MediaQuery.of(context).size.width *
                                                (percentage / 100),
                                        decoration: BoxDecoration(
                                          color: kprimaryColor,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text("$count reviews"),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      ...propertyController
                              .propertyReviewResponse.value.data?.reviews
                              ?.take(5)
                              .map((review) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              review.userFullName?.toString() ??
                                                  "Anonymous",
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            Row(
                                              children: List.generate(
                                                  5,
                                                  (index) => Icon(
                                                        index <
                                                                double.parse(review
                                                                        .brRating!)
                                                                    .floor()
                                                            ? Icons.star
                                                            : Icons.star_border,
                                                        color: kprimaryColor,
                                                        size: 16,
                                                      )),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 4),
                                        Text(review.brDesc ??
                                            "No description provided."),
                                        Divider(),
                                      ],
                                    ),
                                  ))
                              ?.toList() ??
                          [
                            Image.asset(
                              'assets/noreview.png',
                              height: 200,
                              width: 200,
                            ),
                            const Text(
                              "No reviews yet",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                    ],
                  ),

                  // show my review with edit option if available
                  if (propertyController
                          .propertyReviewResponse.value.data?.myReview !=
                      null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Your Review',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                // show dialog to update review
                                reviewController.text = propertyController
                                        .propertyReviewResponse
                                        .value
                                        .data
                                        ?.myReview
                                        ?.where((e) =>
                                            e.brPropId == widget.propertyId)
                                        .last
                                        .brDesc ??
                                    "";

                                rating = double.parse(propertyController
                                        .propertyReviewResponse
                                        .value
                                        .data
                                        ?.myReview
                                        ?.where((e) =>
                                            e.brPropId == widget.propertyId)
                                        .last
                                        .brRating ??
                                    "0");
                                print(rating);
                                print(reviewController.text);

                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                        backgroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        contentPadding:
                                            const EdgeInsets.all(20),
                                        content: SingleChildScrollView(
                                          child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Image.asset(
                                                  'assets/rate_us.jpg', // Placeholder for rating icons similar to the design
                                                  height: 200,
                                                ),
                                                const SizedBox(height: 15),
                                                const Text(
                                                  "Enjoyed the stay?",
                                                  style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                const SizedBox(height: 5),
                                                Text(
                                                  "Rate the property and share your experience",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      color: Colors.grey[600]),
                                                ),
                                                const SizedBox(height: 20),
                                                RatingBar.builder(
                                                  initialRating: rating,
                                                  minRating: 1,
                                                  direction: Axis.horizontal,
                                                  allowHalfRating: false,
                                                  itemCount: 5,
                                                  itemPadding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 4.0),
                                                  itemBuilder: (context, _) =>
                                                      const Icon(
                                                    Icons.star,
                                                    color: kprimaryColor,
                                                  ),
                                                  onRatingUpdate: (ra) {
                                                    rating = ra;

                                                    print("Rating: ${rating}");
                                                  },
                                                ),
                                                const SizedBox(height: 20),
                                                //review input

                                                Column(
                                                  children: [
                                                    TextField(
                                                      controller:
                                                          reviewController,
                                                      maxLines: 4,
                                                      decoration:
                                                          InputDecoration(
                                                        hintText:
                                                            "Write a review",
                                                        border:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 10),
                                                    ElevatedButton(
                                                      onPressed: () {
                                                        // send review to the server
                                                        if (rating == 0) {
                                                          Get.snackbar("Error",
                                                              "Please rate the property",
                                                              snackPosition:
                                                                  SnackPosition
                                                                      .BOTTOM,
                                                              backgroundColor:
                                                                  Colors.red
                                                                      .withOpacity(
                                                                          0.6),
                                                              colorText:
                                                                  Colors.white);
                                                          return;
                                                        }

                                                        final review =
                                                            reviewController
                                                                .text;
                                                        final propertyId =
                                                            widget.bookingData
                                                                .bookPropId;
                                                        final reviewData = {
                                                          "propertyId":
                                                              propertyId,
                                                          "rating": rating,
                                                          "description": review,
                                                          "reviewId": propertyController
                                                              .propertyReviewResponse
                                                              .value
                                                              .data
                                                              ?.myReview
                                                              ?.where((e) =>
                                                                  e.brPropId ==
                                                                  propertyId)
                                                              .last
                                                              .brId,
                                                        };
                                                        print(reviewData);

                                                        userController
                                                            .addReview(
                                                                reviewData)
                                                            .then((_) =>
                                                                propertyController
                                                                    .getPropertyReviews(
                                                                        widget
                                                                            .propertyId));

                                                        Navigator.pop(context);
                                                      },
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        fixedSize: const Size(
                                                            double.maxFinite,
                                                            40),
                                                        backgroundColor:
                                                            kprimaryColor,
                                                        foregroundColor:
                                                            kcontentColor,
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                      ),
                                                      child: const Text(
                                                          "Update Review"),
                                                    ),
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context),
                                                      child: const Text(
                                                        "Not Now",
                                                        style: TextStyle(
                                                            color:
                                                                kprimaryColor),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ]),
                                        ));
                                  },
                                );
                              },
                              icon: const Icon(Icons.edit),
                              color: kprimaryColor,
                            )
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            RatingBar.builder(
                                initialRating: double.parse(propertyController
                                        .propertyReviewResponse
                                        .value
                                        .data
                                        ?.myReview
                                        ?.where((e) =>
                                            e.brPropId == widget.propertyId)
                                        .last
                                        .brRating ??
                                    "0"),
                                minRating: 1,
                                direction: Axis.horizontal,
                                allowHalfRating: true,
                                ignoreGestures: true,
                                itemCount: 5,
                                itemSize: 30,
                                itemPadding:
                                    const EdgeInsets.symmetric(horizontal: 4.0),
                                itemBuilder: (context, _) {
                                  return const Icon(Icons.star,
                                      color: kprimaryColor);
                                },
                                onRatingUpdate: (rating) {}),
                            // const SizedBox(width: 10),
                          ],
                        ),
                        Text(
                          propertyController
                                  .propertyReviewResponse.value.data?.myReview
                                  ?.where(
                                      (e) => e.brPropId == widget.propertyId)
                                  .last
                                  .brDesc ??
                              "",
                          style: const TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildBookingData(BookingHistoryData booking) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking ID: ${booking.bookId}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  'From: ${booking.bookDetailsBtBookFrom}',
                  style: const TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: 15,
                  ),
                ),
              ),
              // const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'To: ${booking.bookDetailsBtBookTo}',
                  style: const TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Booking status: ${booking.bookingStatusBsTitle}',
            style: const TextStyle(
              color: kprimaryColor,
              fontWeight: FontWeight.normal,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
