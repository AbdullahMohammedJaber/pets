import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/widgets/app_icon.dart';

/// A still OpenStreetMap preview centered on a spot, with the app's pin on
/// it. Touch is off so it doesn't fight the page's scroll. It fills its box
/// unless [width]/[height] are given.
class LocationMap extends StatelessWidget {
  final double latitude;
  final double longitude;
  final double? width;
  final double? height;
  final double zoom;
  final double pinSize;
  final BorderRadius? radius;

  const LocationMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.width,
    this.height,
    this.zoom = 15,
    this.pinSize = 32,
    this.radius,
  });

  /// The map of [branch], or null when it has no coordinates.
  static LocationMap? of(
    Branch? branch, {
    double? width,
    double? height,
    double zoom = 15,
    double pinSize = 32,
    BorderRadius? radius,
  }) {
    final lat = branch?.latitude;
    final lng = branch?.longitude;
    if (lat == null || lng == null) return null;
    return LocationMap(
      latitude: lat,
      longitude: lng,
      width: width,
      height: height,
      zoom: zoom,
      pinSize: pinSize,
      radius: radius,
    );
  }

  @override
  Widget build(BuildContext context) {
    final point = LatLng(latitude, longitude);
    final map = SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          FlutterMap(
            // The center only applies on creation; a new spot rebuilds it.
            key: ValueKey(point),
            options: MapOptions(
              initialCenter: point,
              initialZoom: zoom,
              backgroundColor: AppColors.primaryTint,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.none,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.onpoint.pets',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: pinSize,
                    height: pinSize,
                    alignment: Alignment.topCenter,
                    child: AppIcon(AppAssets.mapPin, size: pinSize),
                  ),
                ],
              ),
            ],
          ),
          // OpenStreetMap's tile policy asks for this credit.
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              color: AppColors.white.withValues(alpha: 0.75),
              child: Text(
                '© OpenStreetMap',
                style: AppTextStyles.roboto(7, color: AppColors.grey700),
              ),
            ),
          ),
        ],
      ),
    );
    if (radius == null) return map;
    return ClipRRect(borderRadius: radius!, child: map);
  }
}
