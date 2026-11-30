import 'package:json_annotation/json_annotation.dart';

part 'blog_post.g.dart';

/// Blog post synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class BlogPost {
  const BlogPost({
    this.id,
    required this.title,
    required this.content,
    this.category = 'ai',
    this.pictureLink,
    this.createdAt,
    this.starCount = 0,
    this.isStarred = false,
  }) : assert(
         category == 'ai' ||
             category == 'dsa' ||
             category == 'web-development' ||
             category == 'career' ||
             category == 'personal',
       );

  static const categories = [
    'ai',
    'dsa',
    'web-development',
    'career',
    'personal',
  ];

  factory BlogPost.fromJson(Map<String, dynamic> json) =>
      _$BlogPostFromJson(json);

  @JsonKey(includeToJson: false)
  final int? id;
  final String title;
  final String content;
  @JsonKey(defaultValue: 'ai')
  final String category;
  final String? pictureLink;

  @JsonKey(includeToJson: false)
  final DateTime? createdAt;
  @JsonKey(defaultValue: 0, includeToJson: false)
  final int starCount;
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isStarred;

  Map<String, dynamic> toJson() => _$BlogPostToJson(this);
}
