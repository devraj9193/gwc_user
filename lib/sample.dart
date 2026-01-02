import 'package:flutter/material.dart';
import 'package:super_tooltip/super_tooltip.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(MaterialApp(home: MealListScreen()));
}

// Sample Meal model
class Meal {
  final String mealTypeName;
  final String? itemImage;
  final String type; // "item" or other
  final String? howToPrepare;
  final String? recipeVideoUrl;
  final String? name;
  final String? url;

  Meal({
    required this.mealTypeName,
    this.itemImage,
    required this.type,
    this.howToPrepare,
    this.recipeVideoUrl,
    this.name,
    this.url,
  });
}

class MealListScreen extends StatelessWidget {
  final List<Meal> meals = [
    Meal(
      mealTypeName: "Breakfast",
      type: "item",
      howToPrepare: "Boil eggs",
      recipeVideoUrl: "https://www.sample-videos.com/video123/mp4/480/asdasdas.mp4",
      name: "Boiled Eggs",
    ),
    Meal(
      mealTypeName: "Lunch",
      type: "item",
      howToPrepare: null,
      name: "No Recipe Meal",
    ),
    Meal(
      mealTypeName: "Dinner",
      type: "file",
      url: "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf",
    ),
    Meal(
      mealTypeName: "Snack",
      type: "file",
      url: "https://www.sample-videos.com/audio/mp3/wave.mp3",
    ),
    Meal(
      mealTypeName: "Late Night",
      type: "item",
      howToPrepare: "Cook rice",
      recipeVideoUrl: null,
      name: "Cooked Rice",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Meal Plan")),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: meals.length,
        separatorBuilder: (_, __) => const SizedBox(height: 20),
        itemBuilder: (context, index) {
          final e = meals[index];
          final format = e.recipeVideoUrl?.split('.').last ?? e.url?.split('.').last ?? '';
          return HoverMealItem(meal: e, format: format);
        },
      ),
    );
  }
}

class HoverMealItem extends StatefulWidget {
  final Meal meal;
  final String format;

  const HoverMealItem({required this.meal, required this.format});

  @override
  State<HoverMealItem> createState() => _HoverMealItemState();
}

class _HoverMealItemState extends State<HoverMealItem> {
  late SuperTooltipController _tooltipController;

  @override
  void initState() {
    super.initState();
    _tooltipController = SuperTooltipController();
  }

  @override
  void dispose() {
    _tooltipController.dispose();
    super.dispose();
  }

  void _handleTap() async {
    final e = widget.meal;
    final format = widget.format;

    if (e.type == "item") {
      if (e.howToPrepare == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No Recipe Found")),
        );
      } else if (format == "mp4") {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => DummyVideoScreen(title: e.mealTypeName),
        ));
      } else {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => DummyDetailsScreen(title: e.name ?? e.mealTypeName),
        ));
      }
    } else {
      if (format == "pdf" || format == "mp3" || format == "mp4") {
        final uri = Uri.parse(e.url ?? '');
        if (await canLaunchUrl(uri)) {
          launchUrl(uri);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Could not launch URL")),
          );
        }
      } else {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => DummyDetailsScreen(title: e.name ?? e.mealTypeName),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: SuperTooltip(
        controller: _tooltipController,
        // minWidth: 100,
        // maxWidth: 200,
        // padding: const EdgeInsets.all(8),
        verticalOffset: 20,
        // waitForShow: const Duration(milliseconds: 300),
        // waitForHide: const Duration(milliseconds: 300),
        content: const Padding(
          padding: EdgeInsets.all(8.0),
          child: Text(
            "Tap here for Recipe",
            style: TextStyle(fontSize: 12),
          ),
        ),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.teal.shade100,
          ),
          child: Center(
            child: Text(
              widget.meal.mealTypeName,
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }
}


class DummyVideoScreen extends StatelessWidget {
  final String title;

  const DummyVideoScreen({ required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Video: $title")),
      body: const Center(child: Text("This is the video screen")),
    );
  }
}

class DummyDetailsScreen extends StatelessWidget {
  final String title;

  const DummyDetailsScreen({ required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Details: $title")),
      body: const Center(child: Text("Recipe Details Here")),
    );
  }
}
