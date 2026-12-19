import 'package:material_ui/material_ui.dart';

class TravelTabs extends StatelessWidget {
  const TravelTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.directions_car), text: 'Xe hơi'),
              Tab(icon: Icon(Icons.directions_train), text: 'Tàu hỏa'),
              Tab(icon: Icon(Icons.directions_bike), text: 'Xe đạp'),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [
                Center(child: Icon(Icons.directions_car, size: 150)),
                Center(child: Icon(Icons.directions_train, size: 150)),
                Center(child: Icon(Icons.directions_bike, size: 150)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
