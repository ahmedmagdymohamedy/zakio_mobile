import 'package:flutter_test/flutter_test.dart';
import 'package:zakio/presentation/pages/splash/cubit/start_destination.dart';

void main() {
  test('first launch opens the introduction', () {
    expect(StartDestination.resolve(hasSeenIntro: false, isSignedIn: false), StartDestination.introduction);
  });

  test('intro seen but signed out opens sign-in', () {
    expect(StartDestination.resolve(hasSeenIntro: true, isSignedIn: false), StartDestination.authentication);
  });

  test('a signed-in parent goes home, intro seen on this phone or not', () {
    expect(StartDestination.resolve(hasSeenIntro: true, isSignedIn: true), StartDestination.home);
    expect(StartDestination.resolve(hasSeenIntro: false, isSignedIn: true), StartDestination.home);
  });
}
