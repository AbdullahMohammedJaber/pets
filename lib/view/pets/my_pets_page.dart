import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/pets/pets_cubit.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/load_on_open.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/pets/add_pet_page.dart';
import 'package:pets/view/pets/pet_profile_page.dart';
import 'package:pets/view/pets/widgets/pet_widgets.dart';

class MyPetsPage extends StatelessWidget {
  const MyPetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LoadOnOpen(
      onOpen: (context) => context.read<PetsCubit>().load(),
      child: _view(),
    );
  }

  Widget _view() {
    return BlocBuilder<PetsCubit, PetsState>(
      builder: (context, state) {
        Widget body;
        if (state.pets.isEmpty && state.status == DataStatus.loading) {
          body = const LoadingView();
        } else if (state.pets.isEmpty && state.status == DataStatus.failure) {
          body = ErrorView(
            message: state.message,
            onRetry: context.read<PetsCubit>().load,
            statusCode: state.statusCode,
            loginMessage: 'guest.required.pets'.tr(),
          );
        } else if (state.pets.isEmpty) {
          body = Padding(
            padding: EdgeInsets.only(top: 40.h),
            child: EmptyView(
              image: AppAssets.successEmblem,
              imageSize: 200,
              title: 'pets.my.empty'.tr(),
              actionLabel: 'pets.meet.add'.tr(),
              onAction: () => To(context, const AddPetPage()),
            ),
          );
        } else {
          body = Column(
            children: [
              for (var i = 0; i < state.pets.length; i++) ...[
                if (i > 0) SizedBox(height: 16.h),
                FadeSlideIn.staggered(
                  index: i,
                  offsetY: 16,
                  child: PetListCard(
                    pet: state.pets[i],
                    onViewProfile:
                        () => To(context, PetProfilePage(pet: state.pets[i])),
                  ),
                ),
              ],
            ],
          );
        }
        return PageScaffold(
          title: 'pets.my.title'.tr(),
          horizontalPadding: 24,
          body: body,
        );
      },
    );
  }
}
