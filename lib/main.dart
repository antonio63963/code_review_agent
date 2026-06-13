import 'package:code_review_agent/data/services/ollama_service/ollama_agent_service.dart';
import 'package:code_review_agent/features/chat_content/bloc/chat_content_bloc.dart';
import 'package:code_review_agent/features/file_chat/bloc/file_chat_bloc.dart';
import 'package:code_review_agent/features/get_files/bloc/get_files_bloc.dart';
import 'package:code_review_agent/features/get_files/repositories/get_files_repository.dart';
import 'package:code_review_agent/features/review_code/bloc/review_bloc.dart';
import 'package:code_review_agent/features/review_code/repositories/review_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'my_app.dart';

void main() {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    final ollamaAgentService = OllamaAgentService();

    runApp(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => ChatContentBloc(),
          ),
          BlocProvider(
            create: (context) => GetFilesBloc(
              getFilesRepository: GetFilesRepository(),
            ),
          ),
          BlocProvider(
            create: (context) => ReviewBloc(
              ollamaAgentService: ollamaAgentService,
            ),
          ),
          BlocProvider(
            create: (context) => FileChatBloc(),
          ),
        ],
        child: const MyApp(),
      ),
    );
  } catch (e) {
    print('EERRORO: $e');
  }
}
