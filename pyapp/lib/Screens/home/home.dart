import 'package:flutter/material.dart';
import '../../Database/DatabaseOperations.dart';
import 'Drawer/Currencies.dart';
import 'Drawer/The_classifications.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = true;
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    final categories = await DatabaseOperations.getCategories();
    final enabledCategories =
        categories.where((c) => c['is_enabled'] == 1).toList();

    setState(() {
      _categories = enabledCategories;
      _isLoading = false;
      _tabController = TabController(length: _categories.length, vsync: this);
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Colors.green),
            ),
          )
        : DefaultTabController(
            length: _categories.length,
            child: Scaffold(
              drawer: Drawer(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: <Widget>[
                    const DrawerHeader(
                      decoration: BoxDecoration(color: Colors.green),
                      child: Text(
                        'القائمة الرئيسية',
                        style: TextStyle(color: Colors.white, fontSize: 24),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.category),
                      title: const Text('التصنيفات'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const The_classifications()),
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.monetization_on),
                      title: const Text('العملات'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const Currencies()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              appBar: AppBar(
                title: const Text("الحسابات"),
                centerTitle: true,
                backgroundColor: Colors.green,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {},
                  ),
                ],
                bottom: _categories.isNotEmpty
                    ? PreferredSize(
                        preferredSize: const Size.fromHeight(50),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: TabBar(
                              controller: _tabController,
                              isScrollable: true,
                              indicator: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              labelColor: Colors.green,
                              unselectedLabelColor: Colors.white,
                              labelStyle: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.bold),
                              unselectedLabelStyle: const TextStyle(
                                  fontSize: 13, color: Colors.white70),
                              tabs: _categories
                                  .map(
                                    (cat) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0),
                                      child: Tab(
                                        text: cat['ctgry_name'],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ),
                      )
                    : null,
              ),
              body: _categories.isEmpty
                  ? const Center(child: Text('لا توجد فئات مفعلة'))
                  : TabBarView(
                      controller: _tabController,
                      children: _categories
                          .map(
                            (cat) => Center(
                              child: Card(
                                elevation: 4,
                                margin: const EdgeInsets.all(16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                child: Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Text(
                                    "محتوى ${cat['ctgry_name']}",
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
          );
  }
}
