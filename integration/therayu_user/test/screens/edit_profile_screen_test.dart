import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_bloc.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_event.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_state.dart';
import 'package:therayu_user/models/user_profile/user_profile_model.dart';
import 'package:therayu_user/screens/user_settings/edit_profile_screen.dart';

class MockUserProfileBloc
    extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

void main() {
  late MockUserProfileBloc bloc;

  setUpAll(() {
    registerFallbackValue(LoadUserProfileData());
  });

  setUp(() {
    bloc = MockUserProfileBloc();
  });

  UserProfileModel loadedModel() => UserProfileModel(
        id: '42',
        firstName: 'Asha',
        lastName: 'Rao',
        gender: 'FEMALE',
        bloodGroup: 'O+',
        occupation: 'Teacher',
        addressLine1: '12 MG Road',
        pincode: '560038',
      );

  Widget pumpTarget() => MaterialApp(
        home: BlocProvider<UserProfileBloc>.value(
          value: bloc,
          child: const EditProfileScreen(),
        ),
      );

  testWidgets('prefills the form from UserProfileLoaded', (tester) async {
    when(() => bloc.state).thenReturn(UserProfileLoaded(loadedModel()));
    whenListen(
      bloc,
      const Stream<UserProfileState>.empty(),
      initialState: UserProfileLoaded(loadedModel()),
    );

    await tester.pumpWidget(pumpTarget());
    await tester.pump();

    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Asha'), findsOneWidget); // first name prefilled
    expect(find.text('Rao'), findsOneWidget); // last name prefilled
    expect(find.text('Teacher'), findsOneWidget); // occupation prefilled
    expect(find.text('560038'), findsOneWidget); // pincode prefilled
  });

  testWidgets('tapping Save Changes dispatches UpdateUserProfile', (tester) async {
    when(() => bloc.state).thenReturn(UserProfileLoaded(loadedModel()));
    whenListen(
      bloc,
      const Stream<UserProfileState>.empty(),
      initialState: UserProfileLoaded(loadedModel()),
    );

    await tester.pumpWidget(pumpTarget());
    await tester.pump();

    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pump();

    verify(() => bloc.add(any(that: isA<UpdateUserProfile>()))).called(1);
  });

  testWidgets('shows loading spinner in the button while saving', (tester) async {
    when(() => bloc.state).thenReturn(UserProfileLoading());
    whenListen(
      bloc,
      const Stream<UserProfileState>.empty(),
      initialState: UserProfileLoading(),
    );

    await tester.pumpWidget(pumpTarget());
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });

  testWidgets('shows a snackbar when save fails (UserProfileError)', (tester) async {
    whenListen(
      bloc,
      Stream<UserProfileState>.fromIterable([
        const UserProfileError("Couldn't save profile. Please try again."),
      ]),
      initialState: UserProfileLoaded(loadedModel()),
    );

    await tester.pumpWidget(pumpTarget());
    await tester.pump(); // process the emitted error state
    await tester.pump(); // let the SnackBar appear

    expect(
      find.text("Couldn't save profile. Please try again."),
      findsOneWidget,
    );
  });
}
