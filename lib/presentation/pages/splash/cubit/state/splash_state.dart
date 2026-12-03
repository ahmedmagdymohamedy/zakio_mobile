import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:zakio/presentation/pages/splash/cubit/start_destination.dart';

part 'splash_state.freezed.dart';

@freezed
abstract class SplashState with _$SplashState {
  const factory SplashState({
    /// Null while the splash is still showing; set once it may leave.
    StartDestination? destination,
  }) = _SplashState;
}
