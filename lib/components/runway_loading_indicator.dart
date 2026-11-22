import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';

class RunwayLoadingIndicator extends StatefulWidget {
  const RunwayLoadingIndicator({super.key});

  @override
  State<RunwayLoadingIndicator> createState() => _RunwayLoadingIndicatorState();
}

class _RunwayLoadingIndicatorState extends State<RunwayLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offset;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _offset = Tween(begin: Offset(0, 50), end: Offset(0, -50)).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.9), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 0.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _offset.value,
            child: SvgPicture.asset('assets/svgs/logo.svg', width: 150),
          ),
        );
      },
    );
  }
}
