import 'package:eghtanem_app/features/hadith/presentation/cubit/hadith_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Toggles a like through [HadithCubit] and tells the user if it could not
/// be saved, so a failed write is never silent.
Future<void> toggleHadithLikeWithFeedback(
    BuildContext context, int hadithNumber) async {
  final messenger = ScaffoldMessenger.of(context);
  final saved = await context.read<HadithCubit>().toggleLike(hadithNumber);
  if (!saved) {
    messenger.showSnackBar(
      const SnackBar(content: Text('تعذّر حفظ المفضلة، حاول مرة أخرى.')),
    );
  }
}
