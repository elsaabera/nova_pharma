import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_pos/feature/pos/domain/repositories/invoice_repository.dart';
import 'package:nova_pos/feature/pos/presentation/cubits/pos_cubit.dart';

import 'package:firebase_core/firebase_core.dart';
import 'core/config/firebase/firebase_options.dart';
import 'core/config/routes/app_router.dart';
import 'core/constants/bloc_observer.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/utils/app_logger.dart';
import 'feature/auth/presentation/cubits/login_cubit.dart';
import 'feature/pos/data/repositories/invoice_repository_impl.dart';
import 'feature/pos/data/sources/local_data_source.dart';
import 'feature/pos/data/sources/remote_data_source.dart';
import 'feature/pos/presentation/cubits/invoice_cubit.dart';
import 'feature/admin/data/sources/user_data_source.dart';
import 'feature/admin/presentation/cubits/user_management_cubit.dart';
import 'feature/admin/presentation/cubits/branch_cubit.dart';
import 'feature/admin/data/sources/branch_data_source.dart';
import 'feature/inventory/presentation/cubits/prescription_cubit.dart';
import 'feature/inventory/data/sources/prescription_data_source.dart';
import 'feature/admin/presentation/cubits/commission_cubit.dart';
import 'feature/admin/data/sources/commission_data_source.dart';
import 'feature/analytics/data/analytics_data_source.dart';
import 'feature/analytics/presentation/cubits/analytics_cubit.dart';
import 'core/services/audit_service.dart';
import 'feature/admin/presentation/cubits/audit_cubit.dart';
import 'feature/customer/presentation/cubits/customer_shop_cubit.dart';
import 'feature/inventory/data/sources/supplier_data_source.dart';
import 'feature/inventory/data/sources/category_data_source.dart';
import 'feature/inventory/data/sources/batch_data_source.dart';
import 'feature/inventory/presentation/cubits/supplier_cubit.dart';
import 'feature/inventory/presentation/cubits/category_cubit.dart';
import 'feature/inventory/presentation/cubits/batch_cubit.dart';
import 'feature/inventory/presentation/cubits/inventory_alerts_cubit.dart';
import 'feature/sales/data/sources/return_data_source.dart';
import 'feature/sales/presentation/cubits/return_cubit.dart';
import 'feature/discounts/data/sources/discount_data_source.dart';
import 'feature/discounts/presentation/cubits/discount_cubit.dart';
import 'init.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = MyBlocObserver();

  try {
    AppLogger.info('🔥 Initializing Firebase...');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppLogger.info('✅ Firebase initialized successfully!');
    AppLogger.info(
      '📊 Project ID: ${DefaultFirebaseOptions.currentPlatform.projectId}',
    );
  } catch (e, stackTrace) {
    AppLogger.error(
      '❌ Firebase initialization failed',
      error: e,
      stackTrace: stackTrace,
    );
    rethrow;
  }

  await initializeApp();

  final local = LocalDataSource();
  final remote = RemoteDataSource();
  final invoiceRepo = InvoiceRepositoryImpl(local, remote);

  runApp(
    MyApp(
      invoiceRepository: invoiceRepo,
      remoteDataSource: remote,
      localDataSource: local,
    ),
  );
}

class MyApp extends StatelessWidget {
  final InvoiceRepository invoiceRepository;
  final RemoteDataSource remoteDataSource;
  final LocalDataSource localDataSource;

  const MyApp({
    super.key,
    required this.invoiceRepository,
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(
          create: (_) =>
              InvoiceCubit(invoiceRepository, remoteDataSource, localDataSource)
                ..initializeInvoices(),
        ),
        BlocProvider(
          create: (_) {
            final cubit = PosCubit(
              invoiceRepository,
              remoteDataSource,
              localDataSource,
            );
            cubit.startSyncListener();
            cubit.initializeProducts();
            return cubit;
          },
        ),
        BlocProvider(create: (_) => LoginCubit()),
        BlocProvider(create: (_) => UserManagementCubit(UserDataSource())),
        BlocProvider(create: (_) => CustomerShopCubit(remoteDataSource)),

        // Phase 2: Inventory Management Cubits
        BlocProvider(create: (_) => SupplierCubit(SupplierDataSource())),
        BlocProvider(create: (_) => CategoryCubit(CategoryDataSource())),
        BlocProvider(create: (_) => BatchCubit(BatchDataSource())),
        BlocProvider(
          create: (context) => InventoryAlertsCubit(
            productDataSource: remoteDataSource,
            batchDataSource: BatchDataSource(),
          )..loadAlerts(),
        ),

        // Phase 3A: Returns & Refunds
        BlocProvider(create: (_) => ReturnCubit(ReturnDataSource())),

        // Phase 3B: Discount Engine
        BlocProvider(create: (_) => DiscountCubit(DiscountDataSource())),

        // Phase 5: Multi-Branch Support
        BlocProvider(create: (_) => BranchCubit(BranchDataSource())),

        // Phase 6: Prescription Verification
        BlocProvider(
          create: (_) => PrescriptionCubit(PrescriptionDataSource()),
        ),

        // Phase 7: Commission Tracking
        BlocProvider(create: (_) => CommissionCubit(CommissionDataSource())),

        // Phase 8: Advanced Analytics
        BlocProvider(create: (_) => AnalyticsCubit(AnalyticsDataSource())),

        // Phase 9: Audit Logging
        BlocProvider(create: (_) => AuditCubit(AuditService.instance)),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: AppRouter.router,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
          );
        },
      ),
    );
  }
}
