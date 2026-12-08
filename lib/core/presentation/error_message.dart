import '../errors/api_exception.dart';

String errorMessage(Object error) => error is ApiException
    ? error.message
    : 'Something went wrong. Please try again.';
