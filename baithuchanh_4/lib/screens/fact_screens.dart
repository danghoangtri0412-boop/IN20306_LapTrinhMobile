import 'package:material_ui/material_ui.dart';
import 'package:baithuchanh_4/services/api_services.dart';

class FactScreen extends StatefulWidget {
  const FactScreen({super.key});

  @override
  State<FactScreen> createState() => _FactScreenState();
}

class _FactScreenState extends State<FactScreen> {
  final ApiServices apiService = ApiServices();

  late Future<String?> factFuture;

  @override
  void initState() {
    super.initState();
    factFuture = apiService.getRandomFact();
  }

  void refreshFact() {
    setState(() {
      factFuture = apiService.getRandomFact();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cat Fact'),
        centerTitle: true,
        actions: [
          IconButton(onPressed: refreshFact, icon: const Icon(Icons.refresh)),
        ],
      ),

      body: Center(
        child: FutureBuilder<String?>(
          future: factFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            if (snapshot.hasError) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Lỗi: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: refreshFact,
                    child: const Text('Thử lại'),
                  ),
                ],
              );
            }

            if (snapshot.hasData && snapshot.data != null) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.pets, size: 80, color: Colors.orange),
                    const SizedBox(height: 20),
                    Text(
                      snapshot.data!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      onPressed: refreshFact,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Lấy câu chuyện khác'),
                    ),
                  ],
                ),
              );
            }

            return const Text('Không có dữ liệu');
          },
        ),
      ),
    );
  }
}
