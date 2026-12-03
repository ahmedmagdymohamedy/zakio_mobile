import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zakio/core/resources/string_keys.dart';
import 'package:zakio/presentation/pages/intro/cubit/intro_cubit.dart';
import 'package:zakio/presentation/pages/intro/cubit/state/intro_state.dart';
import 'package:zakio/presentation/widgets/app_icon_button.dart';

/// The music key at the top start corner: a note while the calm music
/// plays, a crossed-out note once the parent turns it off.
class IntroMusicButton extends StatelessWidget {
  const IntroMusicButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<IntroCubit, IntroState, bool>(
      selector: (state) => state.isMusicMuted,
      builder: (context, isMuted) => AppIconButton(
        icon: isMuted ? Icons.music_off_rounded : Icons.music_note_rounded,
        semanticLabel: (isMuted ? StringKeys.musicUnmute : StringKeys.musicMute).tr(),
        onTap: IntroCubit.get(context).toggleMusic,
      ),
    );
  }
}
