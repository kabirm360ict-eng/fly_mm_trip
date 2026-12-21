import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'ticket_clipper.dart';

class FlightCardShimmer extends StatelessWidget {
  const FlightCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ClipPath(
        clipper: TicketClipper(
            bottomSectionHeight: 60.0, notchRadius: 12.0, cornerRadius: 16.0),
        child: Container(
          color: Colors.white,
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // Airline Info
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 120,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Flight Route
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Departure
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSkeletonBox(60, 24),
                                const SizedBox(height: 4),
                                _buildSkeletonBox(40, 14),
                                const SizedBox(height: 2),
                                _buildSkeletonBox(80, 12),
                              ],
                            ),
                          ),
                          // Middle
                          Expanded(
                            flex: 4,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Column(
                                children: [
                                  _buildSkeletonBox(50, 12),
                                  const SizedBox(height: 4),
                                  _buildSkeletonBox(double.infinity, 2),
                                  const SizedBox(height: 4),
                                  _buildSkeletonBox(60, 12),
                                ],
                              ),
                            ),
                          ),
                          // Arrival
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _buildSkeletonBox(60, 24),
                                const SizedBox(height: 4),
                                _buildSkeletonBox(40, 14),
                                const SizedBox(height: 2),
                                _buildSkeletonBox(80, 12),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                // Divider area
                Container(
                  height: 1,
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                ),
                // Bottom Section
                SizedBox(
                  height: 60,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildSkeletonBox(80, 14),
                            const SizedBox(height: 4),
                            _buildSkeletonBox(100, 12),
                          ],
                        ),
                        Row(
                          children: [
                            _buildSkeletonBox(60, 20),
                            const SizedBox(width: 8),
                            _buildSkeletonBox(80, 24),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonBox(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
