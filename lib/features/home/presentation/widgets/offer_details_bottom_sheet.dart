import 'package:flutter/material.dart';

import '../../../../app/routes/app_routes.dart';
import '../../domain/entities/special_offer_entities.dart';

void showOfferDetailsModal(BuildContext context, SpecialOfferDataEntities item) {
  Navigator.pushNamed(context, AppRoutes.exclusiveDealsDetails, arguments: item);
}
