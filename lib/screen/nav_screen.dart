import 'package:flutter/material.dart';
import 'package:library_mobile/screen/form_menu_page.dart';
import 'home_screen.dart';
import 'book_list_screen.dart';

class NavScreen extends StatefulWidget {
  const NavScreen({super.key});

  @override
  State<NavScreen> createState() => _NavScreenState();
}

class _NavScreenState extends State<NavScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [HomeScreen(), BookListScreen(), FormMenuPage()];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Daftar Buku"),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: "Form"),
        ],
      ),
    );
  }
}
