import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/managment/auth/helper_auth.dart';
import 'package:pets/managment/booking/bookings_cubit.dart';
import 'package:pets/managment/notifications/notifications_cubits.dart';
import 'package:pets/managment/pets/pets_cubit.dart';
import 'package:pets/util/fcm/fcm.dart';
import 'package:pets/util/route.dart';
import 'package:pets/view/main/main_shell.dart';

/// Signs out on this device (logout, or after the account is deleted): drops
/// the session and the push token, forgets the shared data and reopens the
/// app as a guest.
Future<void> endSession(BuildContext context) async {
  await HelperAuth.logout();
  // Stops pushes for the signed-out user on this device.
  unawaited(NotificationService().deleteToken());
  if (!context.mounted) return;
  context.read<PetsCubit>().clear();
  context.read<BookingsCubit>().setData(const []);
  context.read<UnreadNotificationsCubit>().setData(0);
  // Back to Home as a guest; Login opens when an account is needed.
  toRemoveAll(const MainShell());
}
