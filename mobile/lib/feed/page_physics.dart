import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// >------------------------------------------------------------------- Constants
// Critically damped (damping = 2·√(stiffness·mass)): settles in ~0.35 s, like iOS paging.
const _spring = SpringDescription(mass: 1, stiffness: 320, damping: 36);
// √(stiffness/mass): a start speed above this times the distance would overshoot the page.
final _springRate = math.sqrt(_spring.stiffness / _spring.mass);

/// Where a pager was last sent (in pages) and where the current drag began (in pixels).
class _Aim {
  double? page;
  double? dragFrom;
}

/// Paging like Photos, for a PageView with `pageSnapping: false` (its own snapping would override this).
/// A flick while a page still settles goes one page past the page it was heading to, so quick flicks
/// add up instead of landing on the same page. The settle spring is fast and never overshoots.
/// Holds per-pager state: give each pager its own instance.
class FluidPagePhysics extends ScrollPhysics {
  FluidPagePhysics({super.parent}) : _aim = _Aim();

  const FluidPagePhysics._(this._aim, ScrollPhysics? parent) : super(parent: parent);

  final _Aim _aim;

  @override
  FluidPagePhysics applyTo(ScrollPhysics? ancestor) => FluidPagePhysics._(_aim, buildParent(ancestor));

  @override
  SpringDescription get spring => _spring;

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    _aim.dragFrom ??= position.pixels;
    return super.applyPhysicsToUserOffset(position, offset);
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    final dragFrom = _aim.dragFrom;
    _aim.dragFrom = null;
    // Past an end and not heading back: the parent bounces it back to that end.
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      _aim.page = null;
      return super.createBallisticSimulation(position, velocity);
    }
    final extent = position.viewportDimension;
    final page = _targetPage(position.pixels / extent, dragFrom, velocity, toleranceFor(position).velocity, extent);
    final target = (page * extent).clamp(position.minScrollExtent, position.maxScrollExtent);
    _aim.page = target / extent;
    if (target == position.pixels) return null;
    final noOvershoot = _springRate * (target - position.pixels).abs();
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity.clamp(-noOvershoot, noOvershoot),
      tolerance: toleranceFor(position),
    );
  }

  /// In: the page now (fractional), where the drag began (null without a drag), release velocity.
  /// Out: the whole page to settle on.
  int _targetPage(double now, double? dragFrom, double velocity, double still, double extent) {
    final aimed = _aim.page;
    // Still heading to [aimed] when touched (or when a gesture on the other axis let go of it).
    final from = dragFrom ?? now * extent;
    final heading = aimed != null && (aimed * extent - from).abs() > 1 && (aimed * extent - from).abs() < extent
        ? aimed.round()
        : null;
    // No drag (caught and released by another gesture, an arrow ending): finish the trip, never add a page.
    if (dragFrom == null || velocity.abs() <= still) return heading ?? now.round();
    if (velocity > 0) return math.max(now.floor() + 1, heading == null ? 0 : heading + 1);
    return math.min(now.ceil() - 1, heading == null ? 1 << 30 : heading - 1);
  }
}
