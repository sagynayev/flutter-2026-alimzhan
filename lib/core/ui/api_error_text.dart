import '../api/api_exception.dart';

String apiErrorText(ApiException error) => switch (error) {
  NoConnectionException() =>
    'You are offline. Check your connection and retry.',
  ServerException(:final status) => 'Server error ($status). Try again.',
  NotFoundException() => 'This item is gone. Go back and refresh the list.',
  UnauthorizedException() => 'Your session expired. Sign in again.',
  BadResponseException() => 'The server returned an unexpected response.',
};
