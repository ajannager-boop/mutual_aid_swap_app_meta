import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/device_location.dart';
import '../../core/place_search.dart';
import '../../core/places.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Place picker with worldwide search (OpenStreetMap Nominatim):
/// street, neighbourhood, district and city names are selectable
/// ("Kerkstraat, Eindhoven"), the seed city list gives instant
/// suggestions, and "Use my location" proposes the detected
/// street area for confirmation. Free text alone never changes
/// the selection, so stored coordinates always come from a real
/// place and stay grid-snapped; house numbers never appear.
class PlacePicker extends StatefulWidget {
  /// Null = no city chosen yet. The picker must never invent a
  /// default city (previously Eindhoven) for users elsewhere.
  final Place? initialPlace;
  final ValueChanged<Place> onChanged;
  final String? errorText;

  const PlacePicker({
    super.key,
    required this.initialPlace,
    required this.onChanged,
    this.errorText,
  });

  @override
  State<PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<PlacePicker> {
  late final TextEditingController _controller;
  Timer? _debounce;
  List<Place> _results = const [];
  bool _searching = false;
  bool _showResults = false;
  bool _failed = false;
  int _requestSeq = 0;
  bool _locating = false;
  Place? _detected;
  String? _locateError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialPlace?.label ?? '');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < 3) {
      setState(() {
        _results = const [];
        _showResults = false;
        _failed = false;
      });
      return;
    }
    // Instant seed matches while the network search runs.
    final seedMatches = kPlaces
        .where((p) =>
            p.city.toLowerCase().contains(query.toLowerCase()) ||
            p.neighborhood.toLowerCase().contains(query.toLowerCase()) ||
            p.label.toLowerCase().contains(query.toLowerCase()))
        .toList();
    setState(() {
      _results = seedMatches;
      _showResults = seedMatches.isNotEmpty;
      _searching = true;
      _failed = false;
    });
    _debounce = Timer(const Duration(milliseconds: 700), () async {
      final seq = ++_requestSeq;
      try {
        final lang = Localizations.localeOf(context).languageCode;
        final found = await searchPlaces(query,
            languageCode: lang, cityHint: widget.initialPlace?.city ?? '');
        if (!mounted || seq != _requestSeq) return;
        final merged = <String, Place>{
          for (final p in seedMatches) p.id: p,
          for (final p in found) p.id: p,
        }.values.toList();
        setState(() {
          _results = merged;
          _showResults = true;
          _searching = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Scrollable.ensureVisible(context,
                duration: const Duration(milliseconds: 250), alignment: 0.15);
          }
        });
      } catch (_) {
        if (!mounted || seq != _requestSeq) return;
        setState(() {
          _searching = false;
          _failed = seedMatches.isEmpty;
          _showResults = true;
        });
      }
    });
  }

  Future<void> _useMyLocation() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _locating = true;
      _detected = null;
      _locateError = null;
    });
    final result = await getDeviceLocation();
    if (!mounted) return;
    switch (result) {
      case DeviceLocationDenied():
        setState(() {
          _locating = false;
          _locateError = l10n.locationDenied;
        });
      case DeviceLocationUnavailable():
        setState(() {
          _locating = false;
          _locateError = l10n.locationUnavailable;
        });
      case DeviceLocationFound(:final latitude, :final longitude):
        try {
          final lang = Localizations.localeOf(context).languageCode;
          final place = await reverseGeocodePlace(latitude, longitude,
              languageCode: lang);
          if (!mounted) return;
          setState(() {
            _locating = false;
            _detected = place;
            _locateError = place == null ? l10n.locationUnavailable : null;
          });
        } catch (_) {
          if (!mounted) return;
          setState(() {
            _locating = false;
            _locateError = l10n.locationUnavailable;
          });
        }
    }
  }

  void _select(Place place) {
    _debounce?.cancel();
    _requestSeq++;
    setState(() {
      _controller.text = place.label;
      _results = const [];
      _showResults = false;
      _searching = false;
      _failed = false;
      _detected = null;
      _locateError = null;
    });
    widget.onChanged(place);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          // Select the current city on focus so typing a new search
          // replaces it instead of appending.
          onTap: () => _controller.selection = TextSelection(
              baseOffset: 0, extentOffset: _controller.text.length),
          onChanged: _onQueryChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: l10n.location,
            hintText: l10n.placeSearchHint,
            errorText: widget.errorText,
            prefixIcon:
                Icon(Icons.location_on_outlined, color: AppColors.textMuted),
            suffixIcon: _searching
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : const Icon(Icons.search_rounded, size: 20),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined, size: 14, color: muted),
              const SizedBox(width: 5),
              Expanded(
                child: Text(l10n.locationPrivacyNote,
                    style:
                        TextStyle(fontSize: 11.5, color: muted, height: 1.3)),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _locating ? null : _useMyLocation,
            icon: _locating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location_rounded, size: 18),
            label: Text(_locating ? l10n.locatingArea : l10n.useMyLocation),
          ),
        ),
        if (_locateError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(_locateError!,
                style: TextStyle(fontSize: 12.5, color: muted, height: 1.3)),
          ),
        if (_detected != null)
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Row(
              children: [
                Icon(Icons.my_location_rounded,
                    size: 18, color: AppColors.primaryOf(context)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.detectedAreaTitle,
                          style: TextStyle(fontSize: 11.5, color: muted)),
                      Text(_detected!.label,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _select(_detected!),
                  child: Text(l10n.useDetectedArea),
                ),
                IconButton(
                  tooltip: l10n.commonClose,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => setState(() => _detected = null),
                ),
              ],
            ),
          ),
        if (_showResults)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: _results.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      _failed ? l10n.placeSearchFailed : l10n.placeSearchEmpty,
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  )
                : Column(
                    children: [
                      for (final place in _results)
                        ListTile(
                          dense: true,
                          leading: Icon(
                              place.isStreet
                                  ? Icons.signpost_outlined
                                  : place.neighborhood.isNotEmpty
                                      ? Icons.holiday_village_outlined
                                      : Icons.location_city_rounded,
                              size: 18,
                              color: AppColors.primaryOf(context)),
                          title: Text(place.label,
                              style: const TextStyle(fontSize: 14)),
                          onTap: () => _select(place),
                        ),
                    ],
                  ),
          ),
      ],
    );
  }
}
