class SpecialOfferDetailsResponseEntities {
  final bool? success;
  final dynamic message;
  final SpecialOfferDetailsResponseDataEntities? data;

  SpecialOfferDetailsResponseEntities({this.success, this.message, this.data});
}

class SpecialOfferDetailsResponseDataEntities {
  final dynamic id;
  final dynamic title;
  final dynamic description;
  final dynamic photo;
  final dynamic type;
  final dynamic status;
  final dynamic createdById;
  final dynamic video;
  final dynamic panel;
  final dynamic createdByName;
  final DateTime? createdAt;

  SpecialOfferDetailsResponseDataEntities({
    this.id,
    this.title,
    this.description,
    this.photo,
    this.type,
    this.status,
    this.createdById,
    this.video,
    this.panel,
    this.createdByName,
    this.createdAt,
  });
}
