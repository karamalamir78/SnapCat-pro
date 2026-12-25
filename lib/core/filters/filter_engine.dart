import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'filter_catalog.dart';

/// State holder for the selected filter. Native preview rendering is supplied
/// by the camera plugin; this class keeps the catalog selection in one place.
class FilterEngine extends ChangeNotifier {
  FilterEngine._();
  static final FilterEngine I = FilterEngine._();

  FilterSpec _active = FilterCatalog.byId('raw');
  double _intensity = 0.8;

  FilterSpec get active => _active;
  double get intensity => _intensity;

  void select(FilterSpec filter) {
    _active = filter;
    notifyListeners();
  }

  void setIntensity(double value) {
    _intensity = value.clamp(0.0, 1.0).toDouble();
    notifyListeners();
  }

  /// Keeps the widget tree usable on platforms where native shader rendering
  /// is not yet available. The camera screen sends filter settings to native.
  Widget apply(Widget child) => child;
}
