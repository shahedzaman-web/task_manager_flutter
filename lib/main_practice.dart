// import 'package:flutter/material.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   void handleDrawerActions(String massage, BuildContext context) {
//     // ScaffoldMessenger.of(
//     //   context,
//     // ).showSnackBar(SnackBar(content: Text(massage)));
//     print(massage);
//     return;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       darkTheme: ThemeData.dark(),
//       color: Colors.blue,
//       home: Scaffold(
//         appBar: AppBar(
//           title: const Text(
//             'Flutter App',

//             style: TextStyle(color: Colors.white),
//           ),
//           backgroundColor: Colors.green,
//           titleSpacing: 0.5,
//           toolbarHeight: 60.0,
//           elevation: 4.0,
//           centerTitle: true,
//           leading: IconButton(
//             icon: const Icon(Icons.menu, color: Colors.white),
//             onPressed: () {},
//           ),
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.search, color: Colors.white),
//               onPressed: () {
//                 handleDrawerActions('Search button pressed', context);
//               },
//             ),
//             IconButton(
//               icon: const Icon(Icons.notifications, color: Colors.white),
//               onPressed: () {
//                 handleDrawerActions('Notification button pressed', context);
//               },
//             ),
//           ],
//         ),
//         body: SafeArea(
//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: const [
//                 Text(
//                   'Hello, Flutter!',
//                   style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                 ),
//                 SizedBox(height: 16),
//                 Text(
//                   'Welcome to your first Flutter app.',
//                   style: TextStyle(fontSize: 16),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/providers/counter_provider.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => CounterProvider(), child: MyApp()),
  );
}

/// Main App
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

/// Use StatefulWidget for BottomNavigationBar
class _MyAppState extends State<MyApp> {
  int currentIndex = 0;

  final List<Widget> pages = const [Home(), Search(), Profile()];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: Text(
            currentIndex == 0
                ? 'Home'
                : currentIndex == 1
                ? 'Search'
                : 'Profile',
          ),
        ),

        /// Body changes on tab click
        body: pages[currentIndex],

        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

/// Home Page
// class Home extends StatefulWidget {
//   const Home({super.key});

//   @override
//   State<Home> createState() => _HomeState();
// }

// class _HomeState extends State<Home> {
//   int counter = 0;

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         spacing: 20,
//         children: [
//           Text(
//             '$counter',
//             style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//           ),
//           OutlinedButton(
//             onPressed: () {
//               setState(() {
//                 counter++;
//               });
//             },
//             child: const Text('Increment'),
//           ),
//         ],
//       ),
//     );
//   }
// }

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '${context.watch<CounterProvider>().count}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          OutlinedButton(
            onPressed: () {
              context.read<CounterProvider>().increment();
            },
            child: const Text('Increment'),
          ),
          OutlinedButton(
            onPressed: () {
              context.read<CounterProvider>().decrement();
            },
            child: const Text('Decrement'),
          ),
        ],
      ),
    );
  }
}

/// Search Page
class Search extends StatelessWidget {
  const Search({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 200,
        height: 50,
        margin: EdgeInsets.all(20),
        padding: EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: Colors.grey),
            SizedBox(width: 8),
            Text(
              '${context.watch<CounterProvider>().count}',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

/// Profile Page
class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      // child: Text('Profile Page'),
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Settings("This is Settings Page"),
            ),
          );
        },
        child: const Text('Go to Settings'),
      ),
    );
  }
}

class Settings extends StatelessWidget {
  final String title;

  const Settings(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('Settings Page')),
    );
  }
}
