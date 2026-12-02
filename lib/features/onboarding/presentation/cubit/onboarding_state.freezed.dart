// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingState()';
}


}

/// @nodoc
class $OnboardingStateCopyWith<$Res>  {
$OnboardingStateCopyWith(OnboardingState _, $Res Function(OnboardingState) __);
}



/// @nodoc


class OnboardingIdle implements OnboardingState {
  const OnboardingIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingState.idle()';
}


}




/// @nodoc


class OnboardingRequestingLocation implements OnboardingState {
  const OnboardingRequestingLocation();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingRequestingLocation);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingState.requestingLocation()';
}


}




/// @nodoc


class OnboardingLocationBlocked implements OnboardingState {
  const OnboardingLocationBlocked(this.failure);
  

 final  Failure failure;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingLocationBlockedCopyWith<OnboardingLocationBlocked> get copyWith => _$OnboardingLocationBlockedCopyWithImpl<OnboardingLocationBlocked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingLocationBlocked&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'OnboardingState.locationBlocked(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $OnboardingLocationBlockedCopyWith<$Res> implements $OnboardingStateCopyWith<$Res> {
  factory $OnboardingLocationBlockedCopyWith(OnboardingLocationBlocked value, $Res Function(OnboardingLocationBlocked) _then) = _$OnboardingLocationBlockedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$OnboardingLocationBlockedCopyWithImpl<$Res>
    implements $OnboardingLocationBlockedCopyWith<$Res> {
  _$OnboardingLocationBlockedCopyWithImpl(this._self, this._then);

  final OnboardingLocationBlocked _self;
  final $Res Function(OnboardingLocationBlocked) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(OnboardingLocationBlocked(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc


class OnboardingCompleted implements OnboardingState {
  const OnboardingCompleted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingCompleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingState.completed()';
}


}




// dart format on
