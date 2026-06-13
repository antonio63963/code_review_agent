import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:code_review_agent/core/themes/my_styles.dart';
import 'package:code_review_agent/core/ui/widgets/right_sidebar_reports/widgets/report_details.dart';
import 'package:code_review_agent/features/chat_content/bloc/chat_content_bloc.dart';
import 'package:code_review_agent/features/review_code/bloc/review_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

class RightSidebarReports extends StatelessWidget {
  const RightSidebarReports({super.key});

  @override
  Widget build(BuildContext context) {
    final chatContentBloc = context.read<ChatContentBloc>();
    final reviewStatus = context.select((ReviewBloc bloc) => bloc.state.status);

    return BlocConsumer<ReviewBloc, ReviewState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        final reports = state.moduleReports;
        return Column(
          children: [
            reviewStatus.isOllamaInprocess
                ? LinearProgressIndicator(
                    minHeight: 3,
                  )
                : SizedBox(height: 3),
            Container(
              padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              width: 300,
              child: reports.isEmpty
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 200,
                          height: 200,
                          alignment: Alignment.center,
                          decoration: MyStyles.containerBorder,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            spacing: 16,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.ban,
                                size: 24,
                                color: Colors.blueAccent,
                              ),
                              Text(
                                'Пока что результатов нет',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: MyColors.white),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      itemBuilder: (_, idx) {
                        final report = reports[idx];
                        return Container(
                          clipBehavior: Clip.antiAlias,
                          width: double.infinity,
                          decoration: MyStyles.containerBorder,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  report.fileName,
                                  style: TextStyle(
                                    color: MyColors.grey,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  textDirection: TextDirection.rtl,
                                ),
                              ),
                              ReportDetails(
                                onTap: () {
                                  chatContentBloc.add(
                                    SetChatContent(reportDetail: report.basic),
                                  );
                                },
                                text: 'header',
                              ),
                              ReportDetails(
                                onTap: () {
                                  chatContentBloc.add(
                                    SetChatContent(
                                      reportDetail: report.problems.toString(),
                                    ),
                                  );
                                },
                                text: 'Problems',
                              ),
                              ReportDetails(
                                onTap: () {
                                  chatContentBloc.add(
                                    SetChatContent(
                                      reportDetail: report.decision,
                                    ),
                                  );
                                },
                                text: 'Dessision',
                              ),
                            ],
                          ),
                        );
                      },
                      separatorBuilder: (_, idx) {
                        // if (idx % 2 == 0) {
                        //   return SizedBox(height: 16);
                        // }
                        return SizedBox(height: 16);
                      },
                      itemCount: reports.length,
                    ),
            ),
          ],
        );
      },
    );
  }
}
