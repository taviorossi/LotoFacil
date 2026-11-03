import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// A [SnackBar] that rises from the bottom edge of the screen when shown and
/// sinks back off it when hidden, instead of Material's fade + grow.
///
/// Use it wherever a SnackBar would go: `messenger.showSnackBar(LotoSnackBar(...))`.
/// The [ScaffoldMessenger] still owns timing, swipe-to-dismiss and actions;
/// this only replaces the transition. It drives the entrance with the
/// messenger's animation and renders a regular [SnackBar] that is already
/// fully shown inside it.
class LotoSnackBar extends SnackBar {
  const LotoSnackBar({
    super.key,
    required super.content,
    super.backgroundColor,
    super.elevation,
    super.margin,
    super.padding,
    super.width,
    super.shape,
    super.hitTestBehavior,
    super.behavior,
    super.action,
    super.actionOverflowThreshold,
    super.showCloseIcon,
    super.closeIconColor,
    super.duration,
    super.persist,
    super.animation,
    super.onVisible,
    super.dismissDirection,
    super.clipBehavior,
  });

  @override
  SnackBar withAnimation(Animation<double> newAnimation, {Key? fallbackKey}) {
    return LotoSnackBar(
      key: key ?? fallbackKey,
      content: content,
      backgroundColor: backgroundColor,
      elevation: elevation,
      margin: margin,
      padding: padding,
      width: width,
      shape: shape,
      hitTestBehavior: hitTestBehavior,
      behavior: behavior,
      action: action,
      actionOverflowThreshold: actionOverflowThreshold,
      showCloseIcon: showCloseIcon,
      closeIconColor: closeIconColor,
      duration: duration,
      persist: persist,
      animation: newAnimation,
      onVisible: onVisible,
      dismissDirection: dismissDirection,
      clipBehavior: clipBehavior,
    );
  }

  @override
  State<SnackBar> createState() => _LotoSnackBarState();
}

class _LotoSnackBarState extends State<SnackBar> {
  CurvedAnimation? _rise;

  @override
  void initState() {
    super.initState();
    _bind();
  }

  @override
  void didUpdateWidget(SnackBar old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _rise?.dispose();
      _bind();
    }
  }

  void _bind() {
    final animation = widget.animation;
    _rise = animation == null
        ? null
        // The same curve both ways: decelerates into place when shown, and
        // (run backwards) starts slowly and speeds up off-screen when hidden.
        : CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _rise?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final shown = SnackBar(
      content: w.content,
      backgroundColor: w.backgroundColor,
      elevation: w.elevation,
      margin: w.margin,
      padding: w.padding,
      width: w.width,
      shape: w.shape,
      hitTestBehavior: w.hitTestBehavior,
      behavior: w.behavior,
      action: w.action,
      actionOverflowThreshold: w.actionOverflowThreshold,
      showCloseIcon: w.showCloseIcon,
      closeIconColor: w.closeIconColor,
      duration: w.duration,
      persist: w.persist,
      // Fully shown: the slide below is the only transition.
      animation: kAlwaysCompleteAnimation,
      onVisible: w.onVisible,
      dismissDirection: w.dismissDirection,
      clipBehavior: w.clipBehavior,
    );
    final rise = _rise;
    if (rise == null) return shown;
    return _RiseFromBottom(
      progress: rise,
      screenHeight: MediaQuery.sizeOf(context).height,
      child: shown,
    );
  }
}

/// Paints its child pushed down by `(1 - progress)` of the distance from its
/// top to the bottom of the screen, so at 0 it sits just off-screen and at 1
/// in place. Layout and hit testing are unaffected (only the paint moves).
class _RiseFromBottom extends SingleChildRenderObjectWidget {
  final Animation<double> progress;
  final double screenHeight;
  const _RiseFromBottom({required this.progress, required this.screenHeight, required super.child});

  @override
  _RenderRise createRenderObject(BuildContext context) => _RenderRise(progress, screenHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderRise renderObject) {
    renderObject
      ..progress = progress
      ..screenHeight = screenHeight;
  }
}

class _RenderRise extends RenderProxyBox {
  _RenderRise(this._progress, this._screenHeight);

  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (value == _progress) return;
    if (attached) {
      _progress.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _progress = value;
    markNeedsPaint();
  }

  double _screenHeight;
  set screenHeight(double value) {
    if (value == _screenHeight) return;
    _screenHeight = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _progress.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final t = _progress.value;
    if (t >= 1) return super.paint(context, offset);
    final top = localToGlobal(Offset.zero).dy;
    final distance = (_screenHeight - top).clamp(size.height, double.infinity);
    super.paint(context, offset + Offset(0, distance * (1 - t)));
  }
}
