import 'package:flutter/material.dart';
import 'package:flutter_application_2/userData_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class UserDataPage extends StatelessWidget {
  final String token;
  final int postId;

  UserDataPage({Key? key, required this.token, required this.postId}) : super(key: key);

  final TextEditingController _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserDataBloc()..add(FetchUserData(token)),
      child: Scaffold(
        appBar: AppBar(title: Text('Profile')),
        body: BlocConsumer<UserDataBloc, UserDataState>(
          listener: (context, state) {
            if (state is UserDataError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: ${state.error}')),
              );
            }
            if (state is CommentSubmitted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Comment posted successfully')),
              );
              _commentController.clear();
            }
          },
          builder: (context, state) {
            if (state is UserDataLoading || state is UserDataInitial) {
              return Center(child: CircularProgressIndicator());
            } else if (state is UserDataLoaded || state is CommentSubmitting || state is CommentSubmitted) {
              final userData = (state as dynamic).userData as Map<String, dynamic>;
              final comments = (state as dynamic).comments as List<dynamic>;

              final isSubmitting = state is CommentSubmitting;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(userData['avatar_url'] ?? ''),
                      backgroundColor: Colors.grey[200],
                    ),
                    SizedBox(height: 20),
                    Text(
                      "${userData['meta']?['first_name'] ?? ''} ${userData['meta']?['last_name'] ?? ''}".trim(),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 30),
                    comments.isEmpty
                        ? Center(child: Text('No comments found.'))
                        : Container(
                            height: 300,
                            child: ListView.builder(
                              shrinkWrap: true,
                              physics: BouncingScrollPhysics(),
                              itemCount: comments.length,
                              itemBuilder: (context, index) {
                                final comment = comments[index];
                                return Container(
                                  margin: EdgeInsets.symmetric(vertical: 8),
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    comment['content'] ?? 'No comment text',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                );
                              },
                            ),
                          ),
                    SizedBox(height: 20),
                    TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: 'Enter a comment...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : () {
                              if (_commentController.text.trim().isEmpty) return;
                              final userId = userData['id'];
                              context.read<UserDataBloc>().add(
                                    SubmitComment(
                                      userId: userId,
                                      comment: _commentController.text.trim(),
                                      token: token,
                                    ),
                                  );
                            },
                      child: isSubmitting
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text('Post Comment'),
                    ),
                  ],
                ),
              );
            } else if (state is UserDataError) {
              return Center(child: Text('Failed to load data: ${state.error}'));
            } else {
              return Center(child: Text('Unknown state'));
            }
          },
        ),
      ),
    );
  }
}
