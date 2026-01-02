import 'package:flutter/material.dart';

class ScratchCardScreen extends StatefulWidget {
  const ScratchCardScreen({Key? key}) : super(key: key);

  @override
  _ScratchCardScreenState createState() => _ScratchCardScreenState();
}

class _ScratchCardScreenState extends State<ScratchCardScreen> {
  final List<Offset> _scratchPoints = [];
  bool _isRevealed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scratch Card'),
        centerTitle: true,
      ),
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Revealed content (image or text)
            if (_isRevealed)
              Container(
                height: 250,
                width: 200,
                alignment: Alignment.center,
                color: Colors.grey,
                child: const Text(
                  "You Won!",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            // Scratchable overlay
            if (!_isRevealed)
              GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    final RenderBox box = context.findRenderObject() as RenderBox;
                    final Offset localPosition = box.globalToLocal(details.localPosition);

                    if (localPosition.dx >= 0 &&
                        localPosition.dy >= 0 &&
                        localPosition.dx <= 200 &&
                        localPosition.dy <= 250) {
                      _scratchPoints.add(localPosition);
                    }

                    // Check if the scratched area is sufficient to reveal
                    if (_calculateScratchedPercentage() > 50) {
                      _isRevealed = true;
                    }
                  });
                },
                child: CustomPaint(
                  size: const Size(200, 250),
                  painter: ScratchCardPainter(_scratchPoints),
                ),
              ),
          ],
        ),
      ),
    );
  }

  double _calculateScratchedPercentage() {
    // Increase the density of scratch points by reducing the size of each scratch point
    const int totalPixels = 200 * 250; // Total number of pixels in the scratch area
    final int scratchedPixels = _scratchPoints.length; // Number of scratched points

    // Return percentage of scratched area
    return (scratchedPixels / totalPixels) * 100;
  }
}

class ScratchCardPainter extends CustomPainter {
  final List<Offset> points;

  ScratchCardPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint overlayPaint = Paint()
      ..color = Colors.grey // Grey overlay for the card background
      ..style = PaintingStyle.fill;

    final Paint scratchPaint = Paint()
      ..color = Colors.white // White scratchable color
      ..blendMode = BlendMode.dstOut; // Scratch effect

    // Draw the grey background
    canvas.drawRect(Offset.zero & size, overlayPaint);

    // Clear the scratched points
    canvas.saveLayer(Offset.zero & size, Paint());
    for (final point in points) {
      canvas.drawCircle(point, 10, scratchPaint); // Smaller radius for higher density of scratch points
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
