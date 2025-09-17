import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:ui' as ui;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Water Level & Torch Switch UI',
      theme: ThemeData(
        brightness: Brightness.dark,
      ),
      home: const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: MyHomeContent(),
        ),
      ),
    );
  }
}

// Combines WaterLevelCard and TorchSwitch vertically
class MyHomeContent extends StatelessWidget {
  const MyHomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: const [
        WaterLevelCard(waterLevel: 40),
        SizedBox(height: 40),
        TorchSwitch(),
      ],
    );
  }
}

class WaterLevelCard extends StatelessWidget {
  final int waterLevel;

  const WaterLevelCard({super.key, required this.waterLevel});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 320,
      decoration: BoxDecoration(
        color: const Color(0xFF22232C),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 24.0, top: 18.0),
              child: Text(
                'Water Level',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const Spacer(),
          AnimatedWaveText(percent: waterLevel / 100),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.only(bottom: 18.0),
            child: Text(
              'Last Update : 1 Min Ago',
              style: TextStyle(
                fontSize: 17,
                color: Colors.white70,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedWaveText extends StatefulWidget {
  final double percent;

  const AnimatedWaveText({super.key, required this.percent});

  @override
  State<AnimatedWaveText> createState() => _AnimatedWaveTextState();
}

class _AnimatedWaveTextState extends State<AnimatedWaveText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String text = '${(widget.percent * 100).round()}%';

    return SizedBox(
      width: 200,
      height: 140,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: WaveTextPainter(
              text: text,
              percent: widget.percent,
              wavePhase: _controller.value * 2 * pi,
            ),
          );
        },
      ),
    );
  }
}

class WaveTextPainter extends CustomPainter {
  final String text;
  final double percent;
  final double wavePhase;

  WaveTextPainter({
    required this.text,
    required this.percent,
    required this.wavePhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final numberText = text.substring(0, text.length - 1);
    final symbolText = text.substring(text.length - 1);

    final numberStyle = TextStyle(
      fontSize: 100,
      fontWeight: FontWeight.bold,
      foreground: Paint()..color = Colors.grey.shade300,
    );

    final symbolStyle = TextStyle(
      fontSize: 60,
      fontWeight: FontWeight.bold,
      foreground: Paint()..color = Colors.grey.shade300,
    );

    final numberPainter = TextPainter(
      text: TextSpan(text: numberText, style: numberStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final symbolPainter = TextPainter(
      text: TextSpan(text: symbolText, style: symbolStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final padding = 8.0;
    final verticalAdjustment = 7.0;

    final totalWidth = numberPainter.width + symbolPainter.width + padding;
    final offsetXNumber = (size.width - totalWidth) / 2;
    final offsetXSymbol = offsetXNumber + numberPainter.width + padding;

    final baseOffsetYNumber = (size.height - numberPainter.height) / 2;

    final baseOffsetYSymbol =
        baseOffsetYNumber + numberPainter.height - symbolPainter.height - verticalAdjustment;

    final baseHeight = baseOffsetYNumber + numberPainter.height - (numberPainter.height * percent);

    Path wavePath = Path();
    wavePath.moveTo(0, size.height);
    for (double i = 0; i < size.width; i++) {
      double dx = i;
      double dy = baseHeight + sin((i / size.width * 2 * pi) + wavePhase) * 12;
      wavePath.lineTo(dx, dy);
    }
    wavePath.lineTo(size.width, size.height);
    wavePath.close();

    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());

    numberPainter.paint(canvas, Offset(offsetXNumber, baseOffsetYNumber));
    symbolPainter.paint(canvas, Offset(offsetXSymbol, baseOffsetYSymbol));

    Paint wavePaint = Paint()
      ..color = const Color(0xFF3282f7)
      ..blendMode = BlendMode.srcIn;

    canvas.drawPath(wavePath, wavePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WaveTextPainter oldDelegate) {
    return oldDelegate.percent != percent || oldDelegate.wavePhase != wavePhase;
  }
}

class TorchSwitch extends StatefulWidget {
  const TorchSwitch({super.key});

  @override
  State<TorchSwitch> createState() => _TorchSwitchState();
}

class _TorchSwitchState extends State<TorchSwitch> {
  bool isOn = false;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _toggleSwitch() {
    setState(() => isOn = !isOn);
    if (isOn) {
      _confettiController.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double width = 160;
    final double height = 60;

    return GestureDetector(
      onTap: _toggleSwitch,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: isOn ? Colors.white : Colors.red,
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(
                color: Colors.grey.shade300,
                width: 2,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: isOn ? null : height * 1.6, // moved off text
                  right: isOn ? height * 1.6 : null,
                  child: Text(
                    isOn ? "on" : "off",
                    style: TextStyle(
                      color: isOn ? Colors.grey : Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                AnimatedAlign(
                  duration: const Duration(milliseconds: 300),
                  alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
                  curve: Curves.ease,
                  child: Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: Container(
                      width: height - 12,
                      height: height - 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(2, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          isOn ? Icons.arrow_back : Icons.arrow_forward,
                          size: 32,
                          color: isOn ? Colors.red : Colors.grey[400],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.red,
                Colors.blue,
                Colors.green,
                Colors.orange,
                Colors.purple,
                Colors.white,
                Colors.yellow,


              ],
            ),
          ),
        ],
      ),
    );
  }
}

