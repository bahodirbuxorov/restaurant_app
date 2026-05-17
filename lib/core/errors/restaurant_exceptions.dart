class RestaurantException implements Exception {
  RestaurantException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class InvalidOrderException extends RestaurantException {
  InvalidOrderException(super.message);
}

class InvalidTableTransitionException extends RestaurantException {
  InvalidTableTransitionException(super.message);
}

class UnauthorisedActionException extends RestaurantException {
  UnauthorisedActionException(super.message);
}

class EmptyKitchenQueueException extends RestaurantException {
  EmptyKitchenQueueException() : super('No commands to undo.');
}
