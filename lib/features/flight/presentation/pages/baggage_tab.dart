import 'package:flutter/material.dart';
import '../../domain/entities/flight_revalidate_entities.dart';

class BaggageTab extends StatelessWidget {
  final FlightRevalidateDataEntities flight;

  const BaggageTab({required this.flight, super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final availability = flight.availability;

    if (availability == null || availability.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: availability.asMap().entries.map((availEntry) {
        final availIndex = availEntry.key;
        final avail = availEntry.value;
        final segments = avail.segments ?? <SegmentEntities>[];

        if (segments.isEmpty) return const SizedBox.shrink();

        // Get route label e.g., "CGP → DAC"
        String fromCode = avail.fromAirport?.toString() ?? '';
        String toCode = avail.toAirport?.toString() ?? '';

        if (fromCode.isEmpty || toCode.isEmpty) {
          if (flight.flights != null && availIndex < flight.flights!.length) {
            final leg = flight.flights![availIndex];
            final firstDep = leg.options?.firstOrNull?.departure;
            final lastArr = leg.options?.lastOrNull?.arrival;
            fromCode =
                firstDep?.airportCode?.toString() ??
                firstDep?.cityCode?.toString() ??
                'DEP';
            toCode =
                lastArr?.airportCode?.toString() ??
                lastArr?.cityCode?.toString() ??
                'ARR';
          } else {
            fromCode = 'DEP';
            toCode = 'ARR';
          }
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 16.0),
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
            side: BorderSide(color: cs.outline.withValues(alpha: 0.15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Route Header e.g. ✈ CGP → DAC
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                color: cs.primary.withValues(alpha: 0.08),
                child: Row(
                  children: [
                    Icon(
                      Icons.flight_takeoff_rounded,
                      size: 15.0,
                      color: cs.primary,
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      '$fromCode → $toCode',
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
              ),

              // Segment Cards Container (No inner border, it flows directly)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: segments.asMap().entries.map((entry) {
                  final index = entry.key;
                  final seg = entry.value;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (index > 0)
                        Divider(
                          height: 1.0,
                          thickness: 1,
                          color: cs.outline.withValues(alpha: 0.15),
                        ),
                      // Segment Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 10.0,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.04),
                        ),
                        child: Text(
                          seg.name?.toString() ?? 'Segment-${index + 1}',
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w700,
                            color: cs.primary.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      // Passenger rows
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: (seg.passenger ?? []).asMap().entries.map((
                            paxEntry,
                          ) {
                            final pIndex = paxEntry.key;
                            final pax = paxEntry.value;
                            final typeCode =
                                pax.type?.toString().trim().toUpperCase() ?? '';
                            String label = typeCode;
                            if (typeCode == 'ADT') label = 'Adult';
                            if (typeCode == 'CNN' || typeCode == 'CHD') {
                              label = 'Child';
                            }
                            if (typeCode == 'INF') label = 'Infant';

                            final baggageStr =
                                pax.baggageInfo?.toString() ?? 'Not Available';

                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: pIndex == (seg.passenger!.length - 1)
                                    ? 0
                                    : 12.0,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.luggage_outlined,
                                    size: 16.0,
                                    color: cs.onSurface.withValues(alpha: 0.6),
                                  ),
                                  const SizedBox(width: 10.0),
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.w500,
                                      color: cs.onSurface.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0,
                                      vertical: 4.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.onSurface.withValues(
                                        alpha: 0.04,
                                      ),
                                      borderRadius: BorderRadius.circular(6.0),
                                    ),
                                    child: Text(
                                      baggageStr,
                                      style: const TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
