import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/features/course/domain/entities/picture_key.dart';

class PictureKeyArt extends StatelessWidget {
  const PictureKeyArt({required this.picture, this.size = 64, super.key});

  final PictureKey picture;
  final double size;

  @override
  Widget build(BuildContext context) {
    final lessonColors = context.lessonColors;
    final game = context.gameColors;
    final colors = context.colors;

    final (
      IconData icon,
      Color background,
      Color foreground,
    ) = switch (picture) {
      PictureKey.man => (
        Icons.man_rounded,
        lessonColors.pictureBlueBg,
        game.gemText,
      ),
      PictureKey.woman => (
        Icons.woman_rounded,
        lessonColors.picturePurpleBg,
        game.unit2Text,
      ),
      PictureKey.boy => (
        Icons.boy_rounded,
        lessonColors.pictureTealBg,
        game.unit3,
      ),
      PictureKey.girl => (
        Icons.girl_rounded,
        lessonColors.pictureAmberBg,
        game.streak,
      ),
      PictureKey.coffee => (
        Icons.coffee_rounded,
        lessonColors.pictureAmberBg,
        game.streak,
      ),
      PictureKey.water => (
        Icons.water_drop_rounded,
        lessonColors.pictureBlueBg,
        game.gem,
      ),
      PictureKey.bread => (
        Icons.bakery_dining_rounded,
        lessonColors.pictureAmberBg,
        game.streak,
      ),
      PictureKey.egg => (
        Icons.egg_rounded,
        lessonColors.pictureAmberBg,
        game.sunShadow,
      ),
      PictureKey.cake => (
        Icons.cake_rounded,
        lessonColors.picturePurpleBg,
        game.unit2Text,
      ),
      PictureKey.pizza => (
        Icons.local_pizza_rounded,
        lessonColors.pictureAmberBg,
        game.heart,
      ),
      PictureKey.taxi => (
        Icons.local_taxi_rounded,
        lessonColors.pictureAmberBg,
        game.sunShadow,
      ),
      PictureKey.bus => (
        Icons.directions_bus_rounded,
        lessonColors.pictureGreenBg,
        colors.primary,
      ),
      PictureKey.train => (
        Icons.train_rounded,
        lessonColors.pictureTealBg,
        game.unit3,
      ),
      PictureKey.airplane => (
        Icons.flight_rounded,
        lessonColors.pictureBlueBg,
        game.gemText,
      ),
      PictureKey.hotel => (
        Icons.hotel_rounded,
        lessonColors.picturePurpleBg,
        game.unit2Text,
      ),
      PictureKey.beach => (
        Icons.beach_access_rounded,
        lessonColors.pictureTealBg,
        game.unit3,
      ),
      PictureKey.house => (
        Icons.home_rounded,
        lessonColors.pictureGreenBg,
        colors.primary,
      ),
    };

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.l),
        ),
        child: Icon(icon, size: size * 0.56, color: foreground),
      ),
    );
  }
}
