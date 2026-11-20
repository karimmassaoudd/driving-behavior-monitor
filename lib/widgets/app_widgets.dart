import 'package:flutter/material.dart';

const darkGreen = Color(0xFF263B31);
const mutedGreen = Color(0xFF507060);
const softGreen = Color(0xFFEDF0E8);

class CarIllustration extends StatelessWidget {
  const CarIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 124,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Color(0xFF79916D), Color(0xFF3C573C)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: const Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _RoadPainter())),
          Center(child: Icon(Icons.directions_car, color: Colors.white, size: 55)),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: darkGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: onPressed,
          child: Text(label),
        ),
      );
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()..color = const Color(0xFF56615A);
    final line = Paint()..color = const Color(0xFFF3EBC9)..strokeWidth = 2;
    canvas.drawPath(
      Path()
        ..moveTo(size.width * .25, size.height)
        ..quadraticBezierTo(size.width * .55, size.height * .45, size.width, size.height * .15)
        ..lineTo(size.width, size.height * .5)
        ..quadraticBezierTo(size.width * .7, size.height * .7, size.width * .5, size.height)
        ..close(),
      road,
    );
    canvas.drawLine(Offset(size.width * .38, size.height), Offset(size.width, size.height * .28), line);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
