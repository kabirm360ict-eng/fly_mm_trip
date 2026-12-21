class UmrahPackageDetailsResponseEntities {
  final bool? success;
  final dynamic message;
  final UmrahPackageDetailsResponseDataEntities? data;

  UmrahPackageDetailsResponseEntities({this.success, this.message, this.data});
}

class UmrahPackageDetailsResponseDataEntities {
  final dynamic id;
  final dynamic packageName;
  final dynamic slug;
  final dynamic description;
  final dynamic duration;
  final DateTime? validTillDate;
  final dynamic groupSize;
  final dynamic b2CPricePerPerson;
  final dynamic b2CDiscount;
  final dynamic b2CDiscountType;
  final DateTime? journeyStartDate;
  final DateTime? journeyEndDate;
  final dynamic itinerary;
  final dynamic totalAccommodation;
  final dynamic totalDestination;
  final dynamic meetingPoint;
  final dynamic paymentPolicy;
  final List<ImageEntities>? images;
  final List<PriceDetailEntities>? priceDetails;
  final dynamic accommodationDetails;
  final dynamic include;

  UmrahPackageDetailsResponseDataEntities({
    this.id,
    this.packageName,
    this.slug,
    this.description,
    this.duration,
    this.validTillDate,
    this.groupSize,
    this.b2CPricePerPerson,
    this.b2CDiscount,
    this.b2CDiscountType,
    this.journeyStartDate,
    this.journeyEndDate,
    this.itinerary,
    this.totalAccommodation,
    this.totalDestination,
    this.meetingPoint,
    this.paymentPolicy,
    this.images,
    this.priceDetails,
    this.accommodationDetails,
    this.include,
  });
}

class ImageEntities {
  final dynamic id;
  final dynamic photo;

  ImageEntities({this.id, this.photo});
}

class PriceDetailEntities {
  final dynamic id;
  final dynamic title;
  final dynamic description;

  PriceDetailEntities({this.id, this.title, this.description});
}
