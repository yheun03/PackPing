import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class Chaenggimi extends StatefulWidget {
  const Chaenggimi({
    super.key,
    this.pose = 'wave',
    this.size = 80,
    this.trigger = 0,
  });

  final String pose;
  final double size;
  final int trigger;

  @override
  State<Chaenggimi> createState() => _ChaenggimiState();
}

class _ChaenggimiState extends State<Chaenggimi>
    with SingleTickerProviderStateMixin {
  late final AnimationController motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  bool reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      motion.stop();
      motion.value = 1;
    } else {
      motion.forward();
    }
  }

  @override
  void didUpdateWidget(covariant Chaenggimi oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!reduceMotion &&
        (oldWidget.pose != widget.pose ||
            oldWidget.trigger != widget.trigger)) {
      motion.forward(from: 0);
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    // 상태는 옆의 제목으로 읽습니다. 장식 이미지가 같은 정보를 반복하지 않습니다.
    child: SizedBox(
      width: widget.size,
      height: widget.size * 440 / 490,
      child: AnimatedBuilder(
        animation: motion,
        builder: (context, child) {
          final t = motion.value;
          final envelope = 1 - t;
          final wave = math.sin(t * math.pi * 6) * envelope;
          final thinking = widget.pose == 'think';
          final celebrating = widget.pose == 'celebrate';
          final bodyAngle = thinking ? wave * .035 : wave * .015;
          final hop = celebrating && t < 1 && !reduceMotion
              ? -math.sin(t * math.pi).abs() * 10
              : 0.0;
          return Transform.translate(
            offset: Offset(0, hop),
            child: Transform.rotate(
              angle: bodyAngle,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/brand/mascot/${widget.pose}-body.png',
                    gaplessPlayback: true,
                  ),
                  Transform.rotate(
                    angle: wave * (thinking ? .055 : .14),
                    alignment: celebrating
                        ? Alignment.center
                        : const Alignment(.5, 0),
                    child: Image.asset(
                      'assets/brand/mascot/${widget.pose}-arms.png',
                      gaplessPlayback: true,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
