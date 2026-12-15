import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/cage_store.dart';
import '../domain/reasoning/param_edit.dart';
import '../domain/reasoning/red_flags.dart';
import '../features/report/weekly_report_screen.dart';
import '../features/backup/backup_screen.dart';
import '../features/cage/cage_detail_screen.dart';
import '../features/cage/cage_edit_screen.dart';
import '../features/cage/cage_list_screen.dart';
import '../features/cage/move_screen.dart';
import '../features/cage/place_screen.dart';
import '../features/case/case_screen.dart';
import '../features/chat/chat_screen.dart';
import '../features/dashboard/cohort_dashboard_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/decisions/decision_screen.dart';
import '../features/expert_settings/edit_screen.dart';
import '../features/expert_settings/expert_screen.dart';
import '../features/expert_settings/proposals_screen.dart';
import '../features/import/import_screen.dart';
import '../features/library/add_document_screen.dart';
import '../features/library/builtin_screen.dart';
import '../features/library/document_screen.dart';
import '../features/library/library_screen.dart';
import '../features/library/read_file.dart';
import '../features/record/cohort_screen.dart';
import '../features/record/day_screen.dart';
import '../features/record/event_screen.dart';
import '../features/record/home_screen.dart';
import '../features/record/new_cohort_screen.dart';
import '../features/referral/signs_screen.dart';
import '../features/settings/ai/ai_screen.dart';
import '../features/settings/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(path: 'ai', builder: (context, state) => const AiScreen()),
          GoRoute(
            path: 'library',
            builder: (context, state) => const LibraryScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) =>
                    AddDocumentScreen(file: state.extra as FileContent?),
              ),
              GoRoute(
                path: 'builtin',
                builder: (context, state) => const BuiltinScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) =>
                    DocumentScreen(state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'chat',
            builder: (context, state) => ChatScreen(
              cageId: state.uri.queryParameters['kandang'],
              cohortId: state.uri.queryParameters['kelompok'],
            ),
          ),
          GoRoute(
            path: 'expert',
            builder: (context, state) => const ExpertScreen(),
            routes: [
              GoRoute(
                path: 'history',
                builder: (context, state) => const ExpertHistoryScreen(),
              ),
              GoRoute(
                path: 'proposals',
                builder: (context, state) => const ProposalsScreen(),
              ),
              GoRoute(
                path: 'values/:kind',
                builder: (context, state) => ExpertEditScreen(
                  editableKinds.firstWhere(
                    (k) => k.code == state.pathParameters['kind'],
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'backup',
            builder: (context, state) => const BackupScreen(),
          ),
          GoRoute(
            path: 'report',
            builder: (context, state) => const WeeklyReportScreen(),
          ),
          GoRoute(
            path: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: 'cases/:id',
            builder: (context, state) =>
                CaseScreen(state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'decide',
                builder: (context, state) =>
                    DecisionScreen(state.pathParameters['id']!),
              ),
              GoRoute(
                path: 'signs',
                builder: (context, state) => SignsScreen(
                  state.pathParameters['id']!,
                  suggested: switch (state.extra) {
                    final Set<RedFlag> found => found,
                    _ => const {},
                  },
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'kandang',
            builder: (context, state) => const CageListScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) =>
                    CageDetailScreen(state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) =>
                        CageEditScreen(state.pathParameters['id']!),
                  ),
                  GoRoute(
                    path: 'move',
                    builder: (context, state) =>
                        MoveScreen(state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: 'new-cohort',
            builder: (context, state) => const NewCohortScreen(),
            routes: [
              GoRoute(
                path: 'place',
                // Without the batch typed in step 1 there is nothing to place.
                redirect: (context, state) =>
                    state.extra is NewCohort ? null : '/new-cohort',
                builder: (context, state) =>
                    PlaceNewScreen(state.extra! as NewCohort),
              ),
            ],
          ),
          GoRoute(
            path: 'cohorts/:id',
            builder: (context, state) =>
                CohortScreen(state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'place',
                builder: (context, state) =>
                    PlaceScreen(state.pathParameters['id']!),
              ),
              GoRoute(
                path: 'day',
                builder: (context, state) => DayScreen(
                  state.pathParameters['id']!,
                  initialDate: switch (state.extra) {
                    final DateTime date => date,
                    _ => null,
                  },
                ),
              ),
              GoRoute(
                path: 'dashboard',
                builder: (context, state) =>
                    CohortDashboardScreen(state.pathParameters['id']!),
              ),
              GoRoute(
                path: 'event',
                builder: (context, state) =>
                    EventScreen(state.pathParameters['id']!),
              ),
              GoRoute(
                path: 'import',
                builder: (context, state) =>
                    ImportScreen(state.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
