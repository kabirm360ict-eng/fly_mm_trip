import 'package:equatable/equatable.dart';
import '../../../domain/entities/fare_rules_entities.dart';

abstract class FareRulesState extends Equatable {
  const FareRulesState();

  @override
  List<Object> get props => [];
}

class FareRulesInitialState extends FareRulesState {}

class FareRulesLoadingState extends FareRulesState {}

class FareRulesSuccessState extends FareRulesState {
  final FareRulesEntities fareRules;

  const FareRulesSuccessState({required this.fareRules});

  @override
  List<Object> get props => [fareRules];
}

class FareRulesFailureState extends FareRulesState {
  final String message;

  const FareRulesFailureState({required this.message});

  @override
  List<Object> get props => [message];
}
