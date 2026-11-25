/// What can go wrong, in the words the screens need.
enum FailureKind { noConnection, badInput, notFound, notMember, duplicate, alreadySold, unexpected }

class AppFailure implements Exception {
  const AppFailure(this.kind, [this.cause]);

  /// Maps the `error` a Cloud Code function answers with.
  factory AppFailure.fromCode(String? code) => switch (code) {
    'BAD_INPUT' => const AppFailure(FailureKind.badInput),
    'NOT_FOUND' => const AppFailure(FailureKind.notFound),
    'NOT_MEMBER' => const AppFailure(FailureKind.notMember),
    'DUPLICATE' => const AppFailure(FailureKind.duplicate),
    'ALREADY_SOLD' => const AppFailure(FailureKind.alreadySold),
    _ => AppFailure(FailureKind.unexpected, code),
  };

  final FailureKind kind;
  final Object? cause;

  bool get isNoConnection => kind == FailureKind.noConnection;

  /// The title of the alert banner.
  String get title => switch (kind) {
    FailureKind.noConnection => 'No connection',
    FailureKind.badInput => 'Check what you typed',
    FailureKind.notFound => 'Not there any more',
    FailureKind.notMember => 'Not in this sale',
    FailureKind.duplicate => 'Already there',
    FailureKind.alreadySold => 'Already sold',
    FailureKind.unexpected => 'Something went wrong',
  };

  /// The line under the title.
  String get message => switch (kind) {
    FailureKind.noConnection => 'Sales need internet so nothing is sold twice.',
    FailureKind.badInput => 'Nothing was saved.',
    FailureKind.notFound => 'Someone may have changed it. Try again.',
    FailureKind.notMember => 'Join the sale again with its code.',
    FailureKind.duplicate => 'That name is already taken.',
    FailureKind.alreadySold => 'Someone else sold it first.',
    FailureKind.unexpected => 'Try again in a moment.',
  };

  @override
  String toString() => 'AppFailure($kind, $cause)';
}
