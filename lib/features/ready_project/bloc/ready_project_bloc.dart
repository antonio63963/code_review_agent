import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'ready_project_event.dart';
part 'ready_project_state.dart';

class ReadyProjectBloc extends Bloc<ReadyProjectEvent, ReadyProjectState> {
  ReadyProjectBloc() : super(ReadyProjectInitial()) {
    on<ReadyProjectEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
