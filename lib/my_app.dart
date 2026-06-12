import 'package:code_review_agent/screens/ai_chat_screen.dart';
import 'package:flutter/material.dart';


//Создаем глобальную переменную для обсервера роутов
//Для activityTracke и попапа "Вы еще тут?" чтоб работал только на 
// активном экране (activityTracker использует ее)
final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        return  MaterialApp(
            debugShowCheckedModeBanner: false,
            home: AiChatScreen(),
            // home: DashboardScreen(),
            // theme: CustomTheme.lightThemeData(context),
            // navigatorObservers: [routeObserver],

            // routes: router,
          
        );
      },
    );
  }
}
