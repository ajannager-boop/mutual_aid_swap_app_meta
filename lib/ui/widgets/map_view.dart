import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/geo.dart';
import '../../core/models/request_model.dart';
import '../../core/places.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'category_style.dart';
import 'translatable_text.dart';
import '../../core/demo/demo_store.dart';

/// Real OpenStreetMap view of open listings.
///
/// Pins are placed at a deterministic approximate point around the
/// listing's city centre — never an exact address — and same-city
/// listings get separable pins.
class ListingMap extends StatefulWidget {
  final List<RequestModel> requests;
  final ValueChanged<RequestModel> onTapRequest;
  final double centerLat;
  final double centerLng;
  final String centerLabel;

  const ListingMap({
    super.key,
    required this.requests,
    required this.onTapRequest,
    required this.centerLat,
    required this.centerLng,
    required this.centerLabel,
  });

  @override
  State<ListingMap> createState() => _ListingMapState();
}

class _ListingMapState extends State<ListingMap> {
  final _controller = MapController();
  String _kind = 'all';
  RequestModel? _selected;

  LatLng get _center {
    if (widget.centerLat == 0 && widget.centerLng == 0) {
      final fallback = placeOrDefault(null);
      return LatLng(fallback.latitude, fallback.longitude);
    }
    return LatLng(widget.centerLat, widget.centerLng);
  }

  List<RequestModel> get _visible => widget.requests
      .where((r) => _kind == 'all' || r.kind == _kind)
      .toList();

  LatLng _pinPoint(RequestModel r) {
    double lat = r.latitude ?? 0;
    double lng = r.longitude ?? 0;
    if (lat == 0 && lng == 0) {
      final place = placeOrDefault(
          r.city.isNotEmpty ? r.city : r.locationLabel);
      lat = place.latitude;
      lng = place.longitude;
    }
    final approx = approximatePoint(r.id, lat, lng);
    return LatLng(approx.lat, approx.lng);
  }

  void _recenter() {
    _controller.move(_center, 12);
    setState(() => _selected = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visible = _visible;
    final selected =
        visible.where((r) => r.id == _selected?.id).firstOrNull;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 12,
              minZoom: 3,
              maxZoom: 18,
              onTap: (_, __) => setState(() => _selected = null),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.nagerlabs.mutualaid',
                maxNativeZoom: 19,
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _center,
                    width: 34,
                    height: 34,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.home_rounded,
                          color: Colors.white, size: 16),
                    ),
                  ),
                  for (final r in visible)
                    Marker(
                      point: _pinPoint(r),
                      width: 48,
                      height: 48,
                      child: GestureDetector(
                        onTap: () => setState(() => _selected = r),
                        child: _Pin(
                          request: r,
                          selected: selected?.id == r.id,
                        ),
                      ),
                    ),
                ],
              ),
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Row(
              children: [
                _KindChip(
                  label: l10n.categoryAll,
                  selected: _kind == 'all',
                  onTap: () => setState(() => _kind = 'all'),
                ),
                const SizedBox(width: 8),
                _KindChip(
                  label: l10n.filterRequests,
                  selected: _kind == 'request',
                  onTap: () => setState(() => _kind = 'request'),
                ),
                const SizedBox(width: 8),
                _KindChip(
                  label: l10n.filterOffers,
                  selected: _kind == 'offer',
                  onTap: () => setState(() => _kind = 'offer'),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context).withOpacity(0.95),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.mapListingsCount(visible.length),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textOf(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 12,
            top: 64,
            child: Column(
              children: [
                _MapButton(
                  icon: Icons.my_location_rounded,
                  tooltip: l10n.mapYourArea,
                  onTap: _recenter,
                ),
                const SizedBox(height: 8),
                _MapButton(
                  icon: Icons.add_rounded,
                  onTap: () => _controller.move(
                      _controller.camera.center,
                      (_controller.camera.zoom + 1).clamp(3, 18)),
                ),
                const SizedBox(height: 8),
                _MapButton(
                  icon: Icons.remove_rounded,
                  onTap: () => _controller.move(
                      _controller.camera.center,
                      (_controller.camera.zoom - 1).clamp(3, 18)),
                ),
              ],
            ),
          ),
          if (visible.isEmpty)
            Positioned(
              left: 16,
              right: 16,
              bottom: 28,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context).withOpacity(0.97),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.map_outlined,
                        color: AppColors.primary, size: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.mapNoListings,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 24,
              child: _SelectedCard(
                request: selected,
                distanceKm: haversineKm(
                  _center.latitude,
                  _center.longitude,
                  _pinPoint(selected).latitude,
                  _pinPoint(selected).longitude,
                ),
                onTap: () => widget.onTapRequest(selected),
              ),
            )
          else
            Positioned(
              left: 12,
              bottom: 24,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context).withOpacity(0.95),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.privacy_tip_outlined,
                        size: 14, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      '${widget.centerLabel} · ${l10n.mapApproximateArea}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  final RequestModel request;
  final bool selected;
  const _Pin({required this.request, required this.selected});

  @override
  Widget build(BuildContext context) {
    final style = categoryStyle(request.offerCategory);
    final color = request.isOffer ? const Color(0xFFF59E0B) : style.color;
    final size = selected ? 46.0 : 40.0;
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: selected ? 3.5 : 2.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.45),
              blurRadius: selected ? 14 : 9,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(style.icon, color: Colors.white, size: selected ? 23 : 20),
      ),
    );
  }
}

class _KindChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _KindChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : AppColors.surfaceOf(context).withOpacity(0.95),
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textOf(context),
          ),
        ),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback onTap;
  const _MapButton({required this.icon, this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: AppColors.surfaceOf(context).withOpacity(0.97),
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: AppColors.primary, size: 21),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class _SelectedCard extends StatelessWidget {
  final RequestModel request;
  final double distanceKm;
  final VoidCallback onTap;
  const _SelectedCard({
    required this.request,
    required this.distanceKm,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = categoryStyle(request.offerCategory);
    final location = request.countryCode.isNotEmpty
        ? '${request.city}, ${request.countryCode}'
        : request.locationLabel;
    return Material(
      color: AppColors.surfaceOf(context).withOpacity(0.98),
      borderRadius: BorderRadius.circular(20),
      elevation: 6,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: style.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(style.icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (DemoStore.instance.translateMessages)
                      TranslatableText(
                        original: request.title,
                        maxLines: 1,
                        showLoading: false,
                        mutedColor: AppColors.mutedOf(context),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textOf(context),
                        ),
                      )
                    else
                      Text(
                        request.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textOf(context),
                        ),
                      ),
                    const SizedBox(height: 3),
                    Text(
                      '${request.isOffer ? l10n.filterOffers : l10n.filterRequests} · '
                      '${localizedCategory(context, request.offerCategory)} · '
                      '$location · ${l10n.mapDistanceKm(distanceKm.toStringAsFixed(1))}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
