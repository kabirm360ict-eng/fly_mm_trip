abstract class Failure {
  final String message;
  final Map<String, dynamic>? data;
  Failure(this.message, {this.data});
}

class ApiFailure extends Failure {
  ApiFailure(super.message, {super.data});
}
