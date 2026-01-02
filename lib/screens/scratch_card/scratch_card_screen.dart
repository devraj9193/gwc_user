import 'package:flutter/material.dart';
import 'package:scratcher/scratcher.dart';

class ScratchCardScreen extends StatefulWidget {
  const ScratchCardScreen({Key? key}) : super(key: key);

  @override
  _ScratchCardScreenState createState() => _ScratchCardScreenState();
}

class _ScratchCardScreenState extends State<ScratchCardScreen>
    with SingleTickerProviderStateMixin {
  double _scratchProgress = 0.0;
  bool _isRevealed = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    );
    _controller.addListener(() {
      setState(() {
        _scratchProgress = 50 + (_controller.value * 50);
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _revealCard() {
    _controller.forward();
    Future.delayed(Duration(milliseconds: 500), () {
      setState(() {
        _isRevealed = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scratch Card'),
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Center(
            child: _isRevealed
                ? const SizedBox(
              height: 250,
              width: 200,
              child: Center(
                child: Image(
                  image: AssetImage('assets/images/Gut welness logo.png'),
                ),
              ),
            )
                : Scratcher(
              color: Colors.grey,
              brushSize: 30,
              threshold: 50, // 50% scratched
              accuracy: ScratchAccuracy.low,
              onChange: (value) {
                setState(() {
                  _scratchProgress = value;
                });
              },
              onThreshold: () {
                if (!_isRevealed) {
                  _revealCard();
                }
              },
              child: const SizedBox(
                height: 250,
                width: 200,
                child: Center(
                  child: Image(
                    image: AssetImage('assets/images/Gut welness logo.png'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
