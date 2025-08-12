import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_application_2/diohelper.dart';


abstract class UserDataEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchUserData extends UserDataEvent {
  final String token;
  FetchUserData(this.token);

  @override
  List<Object?> get props => [token];
}

class FetchUserComments extends UserDataEvent {
  final String token;
  final int postId;
  FetchUserComments({required this.token, required this.postId});

  @override
  List<Object?> get props => [token, postId];
}

class SubmitComment extends UserDataEvent {
  final int userId;
  final String comment;
  final String token;

  SubmitComment({required this.userId, required this.comment, required this.token});

  @override
  List<Object?> get props => [userId, comment, token];
}

// STATES
abstract class UserDataState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UserDataInitial extends UserDataState {}

class UserDataLoading extends UserDataState {}

class UserDataLoaded extends UserDataState {
  final Map<String, dynamic> userData;
  final List<dynamic> comments;

  UserDataLoaded({required this.userData, required this.comments});

  @override
  List<Object?> get props => [userData, comments];
}

class UserDataError extends UserDataState {
  final String error;
  UserDataError(this.error);

  @override
  List<Object?> get props => [error];
}

class CommentSubmitting extends UserDataState {
  final Map<String, dynamic> userData;
  final List<dynamic> comments;

  CommentSubmitting({required this.userData, required this.comments});

  @override
  List<Object?> get props => [userData, comments];
}

class CommentSubmitted extends UserDataState {
  final Map<String, dynamic> userData;
  final List<dynamic> comments;

  CommentSubmitted({required this.userData, required this.comments});

  @override
  List<Object?> get props => [userData, comments];
}


class UserDataBloc extends Bloc<UserDataEvent, UserDataState> {
  UserDataBloc() : super(UserDataInitial()) {
    Map<String, dynamic>? _userData;
    List<dynamic> _comments = [];

    on<FetchUserData>((event, emit) async {
      emit(UserDataLoading());
      try {
        final response = await DioHelper.getData(url: 'account', token: event.token);
        _userData = response.data;

        final commentsResponse = await DioHelper.postLessonQuestions(token: event.token, postId: 32192);
        _comments = commentsResponse.data['posts'] ?? [];

        emit(UserDataLoaded(userData: _userData!, comments: _comments));
      } catch (e) {
        emit(UserDataError(e.toString()));
      }
    });

    on<FetchUserComments>((event, emit) async {
      if (_userData == null) {
        emit(UserDataError("User data not loaded"));
        return;
      }
      emit(UserDataLoading());
      try {
        final response = await DioHelper.postLessonQuestions(token: event.token, postId: event.postId);
        _comments = response.data['posts'] ?? [];
        emit(UserDataLoaded(userData: _userData!, comments: _comments));
      } catch (e) {
        emit(UserDataError(e.toString()));
      }
    });

    on<SubmitComment>((event, emit) async {
      if (_userData == null) {
        emit(UserDataError("User data not loaded"));
        return;
      }
      emit(CommentSubmitting(userData: _userData!, comments: _comments));
      try {
        await DioHelper.postComment(id: event.userId, comment: event.comment, token: event.token);
        
        final commentsResponse = await DioHelper.postLessonQuestions(token: event.token, postId: 32192);
        _comments = commentsResponse.data['posts'] ?? [];
        emit(CommentSubmitted(userData: _userData!, comments: _comments));
        
        emit(UserDataLoaded(userData: _userData!, comments: _comments));
      } catch (e) {
        emit(UserDataError(e.toString()));
      }
    });
  }
}
