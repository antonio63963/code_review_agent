part of 'agent_bloc.dart';

sealed class AgentState extends Equatable {
  const AgentState();
  
  @override
  List<Object> get props => [];
}

final class AgentInitial extends AgentState {}
