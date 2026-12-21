import 'package:baithuchanh_4/screens/register_screens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:baithuchanh_4/screens/fact_screens.dart';
import 'package:baithuchanh_4/screens/login_screens.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final List<Widget> screens = [
    const FactScreen(),
    const RegisterScreen(),
    const LoginScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: screens),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Cat Fact'),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_add),
            label: 'Đăng ký',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.login), label: 'Đăng nhập'),
        ],
      ),
    );
  }
}
