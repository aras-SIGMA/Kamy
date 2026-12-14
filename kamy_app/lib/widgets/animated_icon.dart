import 'package:flutter/material.dart';
import 'package:lordicon/lordicon.dart';

/// Menampilkan ikon Lordicon dari aset lokal dengan ukuran tetap.
class KamyAnimatedIcon extends StatefulWidget {
  const KamyAnimatedIcon({
    required super.key,
    required this.asset,
    required this.size,
    this.color,
    this.animate = true,
  });

  final String asset;
  final double size;
  final Color? color;
  final bool animate;

  @override
  State<KamyAnimatedIcon> createState() => _KamyAnimatedIconState();
}

class _KamyAnimatedIconState extends State<KamyAnimatedIcon> {
  late final IconController _controller;

  @override
  void initState() {
    super.initState();
    _controller = IconController.assets(widget.asset);
    _controller.addStatusListener(_playWhenReady);
  }

  @override
  void didUpdateWidget(covariant KamyAnimatedIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate == oldWidget.animate) {
      return;
    }
    if (widget.animate && _controller.isReady) {
      _controller.playFromBeginning();
    } else if (!widget.animate) {
      _controller.pause();
    }
  }

  void _playWhenReady(ControllerStatus status) {
    if (status == ControllerStatus.ready && widget.animate) {
      _controller.playFromBeginning();
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconViewer(
      controller: _controller,
      width: widget.size,
      height: widget.size,
      colorize: widget.color,
    );
  }
}
