import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/geo.dart';
import '../../core/map_clustering.dart';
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
  bool _tileError = false;
  int _tileEpoch = 0;
  double _zoom = 12;
  double _rotation = 0;
  bool _rotationLocked = false;

  /// No profile city = no invented home. The map opens on a world
  /// view instead of pretending the user lives in Eindhoven.
  bool get _hasCenter => !(widget.centerLat == 0 && widget.centerLng == 0);

  LatLng get _center => _hasCenter
      ? LatLng(widget.centerLat, widget.centerLng)
      : const LatLng(25, 10);

  double get _initialZoom => _hasCenter ? 12 : 3;

  List<RequestModel> get _visible =>
      widget.requests.where((r) => _kind == 'all' || r.kind == _kind).toList();

  /// Null when the listing has no usable coordinates: such pins
  /// are skipped rather than dumped on a default city.
  LatLng? _pinPoint(RequestModel r) {
    double? lat = r.latitude;
    double? lng = r.longitude;
    if (lat == null || lng == null || (lat == 0 && lng == 0)) {
      final place = placeByLabel(r.city.isNotEmpty ? r.city : r.locationLabel);
      if (place == null) return null;
      lat = place.latitude;
      lng = place.longitude;
    }
    final approx = approximatePoint(r.id, lat, lng);
    return LatLng(approx.lat, approx.lng);
  }

  void _recenter() {
    _controller.move(_center, _initialZoom);
    // Recenter also resets rotation to north-up, like Google Maps.
    // (flutter_map is 2D: rotation exists, tilt does not.)
    _controller.rotate(0);
    setState(() {
      _selected = null;
      _zoom = _initialZoom;
      _rotation = 0;
    });
  }

  void _resetNorth() {
    _controller.rotate(0);
    setState(() => _rotation = 0);
  }

  /// Locking rotation also snaps back to north-up, so "locked"
  /// always means the familiar north-up map.
  void _toggleRotationLock() {
    setState(() => _rotationLocked = !_rotationLocked);
    if (_rotationLocked) _resetNorth();
  }

  /// Screen-reader / list alternative to the pins: every visible
  /// listing as a tappable row.
  void _showList(List<RequestModel> visible) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(l10n.mapListingsCount(visible.length),
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800)),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: visible.length,
                  itemBuilder: (_, i) {
                    final r = visible[i];
                    final style = categoryStyle(r.offerCategory);
                    return ListTile(
                      leading: Icon(style.icon, color: style.color),
                      title: Text(r.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text([
                        localizedCategory(ctx, r.offerCategory),
                        if (r.city.isNotEmpty) r.city,
                      ].join(' · ')),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        widget.onTapRequest(r);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visible = _visible;
    final selected = visible.where((r) => r.id == _selected?.id).firstOrNull;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              // Behind tiles (loading / failed): match the theme
              // instead of flutter_map's light grey in dark mode.
              backgroundColor: AppColors.isDark(context)
                  ? AppColors.darkBackground
                  : AppColors.softCream,
              initialCenter: _center,
              initialZoom: _initialZoom,
              minZoom: 3,
              maxZoom: 18,
              // Rotation lock: drop the rotate gesture flag while
              // keeping pan/pinch/double-tap zoom.
              interactionOptions: InteractionOptions(
                flags: _rotationLocked
                    ? InteractiveFlag.all & ~InteractiveFlag.rotate
                    : InteractiveFlag.all,
              ),
              onTap: (_, __) => setState(() => _selected = null),
              onPositionChanged: (camera, _) {
                if (!mounted) return;
                if ((camera.zoom - _zoom).abs() > 0.01 ||
                    (camera.rotation - _rotation).abs() > 0.1) {
                  setState(() {
                    _zoom = camera.zoom;
                    _rotation = camera.rotation;
                  });
                }
              },
            ),
            children: [
              TileLayer(
                key: ValueKey(
                    'tiles-$_tileEpoch-${AppColors.isDark(context)}'),
                // OSM tiles are light-only; in dark mode run them
                // through invert + hue-rotate(180) so streets stay
                // readable on a deep-pine ground (verified on a
                // real Eindhoven tile).
                tileBuilder: AppColors.isDark(context)
                    ? (context, tileWidget, tile) => ColorFiltered(
                          colorFilter: const ColorFilter.matrix([
                            0.574, -1.430, -0.144, 0, 255, //
                            -0.426, -0.430, -0.144, 0, 255, //
                            -0.426, -1.430, 0.856, 0, 255, //
                            0, 0, 0, 1, 0,
                          ]),
                          child: tileWidget,
                        )
                    : null,
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.nagerlabs.elver',
                maxNativeZoom: 19,
                errorTileCallback: (tile, error, stackTrace) {
                  if (!_tileError && mounted) {
                    setState(() => _tileError = true);
                  }
                },
              ),
              MarkerLayer(
                markers: [
                  if (_hasCenter)
                    Marker(
                      point: _center,
                      width: 44,
                      height: 44,
                      child: Semantics(
                        label: l10n.mapYourArea,
                        child: Center(
                          child: Container(
                            width: 34,
                            height: 34,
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
                      ),
                    ),
                  // Pins cluster into counted groups at low zoom
                  // and separate as the user zooms in (pure-Dart
                  // grid clustering, core/map_clustering.dart).
                  for (final cluster in clusterPins<RequestModel>(
                    visible,
                    zoom: _zoom,
                    pointOf: (r) {
                      final point = _pinPoint(r);
                      return point == null
                          ? null
                          : (lat: point.latitude, lng: point.longitude);
                    },
                  ))
                    if (cluster.isCluster)
                      Marker(
                        point: LatLng(cluster.lat, cluster.lng),
                        width: 52,
                        height: 52,
                        child: Semantics(
                          button: true,
                          label: l10n.mapClusterCount(cluster.items.length),
                          child: GestureDetector(
                            onTap: () {
                              final target =
                                  (_zoom + 2).clamp(3, 18).toDouble();
                              _controller.move(
                                  LatLng(cluster.lat, cluster.lng), target);
                              setState(() => _zoom = target);
                            },
                            child: Center(
                              child: Container(
                                width: 46,
                                height: 46,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          AppColors.primary.withOpacity(0.45),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text('${cluster.items.length}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800)),
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Marker(
                        point: LatLng(cluster.lat, cluster.lng),
                        width: 48,
                        height: 48,
                        child: Semantics(
                          button: true,
                          label: l10n.mapPinLabel(
                            cluster.items.single.title,
                            cluster.items.single.city.isNotEmpty
                                ? cluster.items.single.city
                                : cluster.items.single.locationLabel,
                          ),
                          selected: selected?.id == cluster.items.single.id,
                          child: GestureDetector(
                            onTap: () => setState(
                                () => _selected = cluster.items.single),
                            child: _Pin(
                              request: cluster.items.single,
                              selected: selected?.id == cluster.items.single.id,
                            ),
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
                // Compass is always visible (dimmed at north,
                // highlighted when rotated) so users can find the
                // reset-north action before they need it.
                _MapButton(
                  icon: Icons.navigation_rounded,
                  tooltip: l10n.mapResetNorth,
                  onTap: _resetNorth,
                  iconRotationDeg: -_rotation,
                  highlighted: _rotation.abs() > 0.5,
                  dimmed: _rotation.abs() <= 0.5,
                ),
                const SizedBox(height: 8),
                _MapButton(
                  icon: _rotationLocked
                      ? Icons.lock_rounded
                      : Icons.lock_open_rounded,
                  tooltip: _rotationLocked
                      ? l10n.mapUnlockRotation
                      : l10n.mapLockRotation,
                  onTap: _toggleRotationLock,
                  highlighted: _rotationLocked,
                ),
                const SizedBox(height: 8),
                _MapButton(
                  icon: Icons.my_location_rounded,
                  tooltip: l10n.mapYourArea,
                  onTap: _recenter,
                ),
                const SizedBox(height: 8),
                _MapButton(
                  icon: Icons.add_rounded,
                  tooltip: l10n.mapZoomIn,
                  onTap: () => _controller.move(_controller.camera.center,
                      (_controller.camera.zoom + 1).clamp(3, 18)),
                ),
                const SizedBox(height: 8),
                _MapButton(
                  icon: Icons.remove_rounded,
                  tooltip: l10n.mapZoomOut,
                  onTap: () => _controller.move(_controller.camera.center,
                      (_controller.camera.zoom - 1).clamp(3, 18)),
                ),
                const SizedBox(height: 8),
                _MapButton(
                  icon: Icons.list_rounded,
                  tooltip: l10n.mapListView,
                  onTap: () => _showList(visible),
                ),
              ],
            ),
          ),
          if (_tileError)
            Positioned(
              left: 16,
              // Leave the right button column uncovered.
              right: 68,
              top: 64,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context).withOpacity(0.97),
                  borderRadius: BorderRadius.circular(16),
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
                    Icon(Icons.cloud_off_outlined,
                        color: AppColors.amberOf(context), size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(l10n.mapTilesFailed,
                          style: TextStyle(
                              fontSize: 12.5,
                              height: 1.35,
                              color: AppColors.textOf(context))),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _tileError = false;
                        _tileEpoch++;
                      }),
                      child: Text(l10n.commonRetry),
                    ),
                  ],
                ),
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
                    Icon(Icons.map_outlined,
                        color: AppColors.primaryOf(context), size: 26),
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
                distanceKm: _hasCenter && _pinPoint(selected) != null
                    ? haversineKm(
                        _center.latitude,
                        _center.longitude,
                        _pinPoint(selected)!.latitude,
                        _pinPoint(selected)!.longitude,
                      )
                    : null,
                onTap: () => widget.onTapRequest(selected),
              ),
            )
          else if (widget.centerLabel.isNotEmpty)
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
                    Icon(Icons.privacy_tip_outlined,
                        size: 14, color: AppColors.primaryOf(context)),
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
    final color = request.isOffer ? AppColors.accentText : style.color;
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
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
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
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback onTap;

  /// Rotates the icon itself (compass needle pointing north).
  final double iconRotationDeg;

  /// Amber fill: compass while rotated, lock while locked.
  final bool highlighted;

  /// Faded at rest (compass already pointing north).
  final bool dimmed;
  const _MapButton({
    required this.icon,
    this.tooltip,
    required this.onTap,
    this.iconRotationDeg = 0,
    this.highlighted = false,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: highlighted
          ? AppColors.amber
          : AppColors.surfaceOf(context).withOpacity(0.97),
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Transform.rotate(
            angle: iconRotationDeg * 3.141592653589793 / 180,
            child: Icon(icon,
                color: highlighted
                    ? AppColors.primaryDark
                    : AppColors.primaryOf(context),
                size: 21),
          ),
        ),
      ),
    );
    final faded = dimmed ? Opacity(opacity: 0.55, child: button) : button;
    if (tooltip == null) return faded;
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(message: tooltip!, child: faded),
    );
  }
}

class _SelectedCard extends StatelessWidget {
  final RequestModel request;
  final double? distanceKm;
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
                      [
                        request.isOffer
                            ? l10n.filterOffers
                            : l10n.filterRequests,
                        localizedCategory(context, request.offerCategory),
                        if (location.isNotEmpty) location,
                        if (distanceKm != null)
                          l10n.mapDistanceKm(distanceKm!.toStringAsFixed(1)),
                      ].join(' · '),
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
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.primaryOf(context)),
            ],
          ),
        ),
      ),
    );
  }
}
