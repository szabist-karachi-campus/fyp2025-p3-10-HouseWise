import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:housewise/admin-features/defaulters/repository/defaulter_repository.dart';
import 'package:housewise/data/dataProvider/defaulter_provider.dart';
import 'package:provider/provider.dart';
import 'package:housewise/config/routes/routes.dart';
import 'package:housewise/config/routes/routes_name.dart';

// Existing imports
import 'data/dataProvider/bill_Provider.dart';
import 'data/dataProvider/domestic_req_Data.dart';
import 'data/dataProvider/usernameprovider.dart';
import 'data/dataProvider/userprovider.dart';
import 'data/network/base_api.dart';
import 'data/network/network_services.dart';
import 'dosmestic/repo/req_repo.dart';
import 'features/bills/repository/bill_repo.dart';
import 'features/home/repository/home_repository.dart';
import 'features/water-usage/repo/usagerepo.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserDashboardProvider(
            repository: UserDashboardRepository(api: NetworkServicesApi()),
          )
            ..fetchWaterUsageData()
            ..fetchNotices(),
        ),
        ChangeNotifierProvider(
          create: (_) => BillingProvider(
            repository: BillingRepository(api: NetworkServicesApi()),
          )..fetchBillingHistory(),
        ),
        ChangeNotifierProvider(
          create: (_) => DefaultersProvider(
            repository: DefaultersRepository(api: NetworkServicesApi()),
          )..fetchDefaulters(),
        ),
        Provider<YearlyUsageRepository>(
          create: (_) => YearlyUsageRepository(api: NetworkServicesApi()),
        ),
        ChangeNotifierProvider(
          create: (_) => MaintenanceReportProvider(
            repository: MaintenanceReportRepository(api: NetworkServicesApi()),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProvider(
            repository: UserRepository(api: NetworkServicesApi()),
          ),
        )
      ],
      child: const MyApp(),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HouseWise',
      debugShowCheckedModeBanner: false,
      initialRoute: RoutesName.LOGIN,
      onGenerateRoute: Routes.generateRoute,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
    );
  }
}
