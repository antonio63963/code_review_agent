import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:code_review_agent/core/themes/my_styles.dart';
import 'package:code_review_agent/core/ui/widgets/right_sidebar_reports/widgets/report_details.dart';
import 'package:code_review_agent/features/file_chat/bloc/file_chat_bloc.dart';
import 'package:code_review_agent/features/review_code/bloc/review_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

class RightSidebarReports extends StatelessWidget {
  const RightSidebarReports({super.key});

  @override
  Widget build(BuildContext context) {
    final reviewStatus = context.select((ReviewBloc bloc) => bloc.state.status);
    final fileChatBloc = context.read<FileChatBloc>();

    return BlocConsumer<ReviewBloc, ReviewState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        final reports = state.moduleReports;
        return Container(
          padding: EdgeInsets.symmetric(
            // vertical: 24,
            horizontal: 16,
          ),
          width: 300,
          child: Column(
            children: [
              reviewStatus.isOllamaInprocess
                  ? LinearProgressIndicator(
                      minHeight: 3,
                      backgroundColor: MyColors.cardColor,
                    )
                  : SizedBox(height: 3),
              SizedBox(height: 24),
              reports.isEmpty
                  ? Expanded(
                      child: Center(
                        child: Container(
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
                      ),
                    )
                  : Expanded(
                      child: ListView.separated(
                        itemBuilder: (_, idx) {
                          final report = reports[idx];
                          return Material(
                            clipBehavior: Clip.antiAlias,
                            borderRadius: MyStyles.borderRadiusS,
                            child: InkWell(
                              onTap: () {
                                fileChatBloc.add(
                                  SelectRoomEvent(report.fileName),
                                );
                              },
                              child: Ink(
                                padding: const EdgeInsets.all(8.0),
                                width: double.infinity,
                                decoration: MyStyles.containerBorder,
                                child: Column(
                                  spacing: 12,
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      spacing: 8,
                                      children: [
                                        Icon(
                                          LucideIcons.file,
                                          size: 24,
                                          color: Colors.blueAccent,
                                        ),
                                        Text(
                                          report.shortName,
                                          style: TextStyle(
                                            fontSize: 18,
                                            color: MyColors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      report.fileName,
                                      style: TextStyle(
                                        color: MyColors.grey,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      textDirection: TextDirection.rtl,
                                    ),
                                    Row(
                                      children: [
                                        Icon(
                                          LucideIcons.timerOff,
                                          size: 16,
                                          color: MyColors.grey,
                                        ),
                                        Text(
                                          '${report.totalDurationSec.toString()} сек.',
                                          style: TextStyle(
                                            color: MyColors.grey,
                                          ),
                                        ),
                                      ],
                                    ),

                                    // ReportDetails(
                                    //   onTap: () {
                                    //     chatContentBloc.add(
                                    //       SetChatContent(
                                    //         reportDetail: report.basic,
                                    //       ),
                                    //     );
                                    //   },
                                    //   text: 'header',
                                    // ),
                                    // ReportDetails(
                                    //   onTap: () {
                                    //     chatContentBloc.add(
                                    //       SetChatContent(
                                    //         reportDetail: report.problems
                                    //             .toString(),
                                    //       ),
                                    //     );
                                    //   },
                                    //   text: 'Problems',
                                    // ),
                                    // ReportDetails(
                                    //   onTap: () {
                                    //     chatContentBloc.add(
                                    //       SetChatContent(
                                    //         reportDetail: report.decision,
                                    //       ),
                                    //     );
                                    //   },
                                    //   text: 'Dessision',
                                    // ),
                                  ],
                                ),
                              ),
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
          ),
        );
      },
    );
  }
}
