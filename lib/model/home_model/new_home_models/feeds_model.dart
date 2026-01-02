
import 'package:gwc_customer_web/model/home_model/new_home_models/feedback_model.dart';

class Feed {
  List<String> image;
  String thumbnail;
  FeedClass feed;
  String ago;
  int likes;
  List<Comment> comments;

  Feed({
    required this.image,
    required this.thumbnail,
    required this.feed,
    required this.ago,
    required this.likes,
    required this.comments,
  });

  factory Feed.fromJson(Map<String, dynamic> json) => Feed(
    image: List<String>.from(json["image"].map((x) => x)),
    thumbnail: json["thumbnail"],
    feed: FeedClass.fromJson(json["feed"]),
    ago: json["ago"],
    likes: json["likes"],
    comments: List<Comment>.from(json["comments"].map((x) => Comment.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "image": List<dynamic>.from(image.map((x) => x)),
    "thumbnail": thumbnail,
    "feed": feed.toJson(),
    "ago": ago,
    "likes": likes,
    "comments": List<dynamic>.from(comments.map((x) => x.toJson())),
  };
}

class Comment {
  int id;
  int feedId;
  int type;
  String value;
  DateTime createdAt;
  DateTime updatedAt;

  Comment({
    required this.id,
    required this.feedId,
    required this.type,
    required this.value,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
    id: json["id"],
    feedId: json["feed_id"],
    type: json["type"],
    value: json["value"].toString(),
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "feed_id": feedId,
    "type": type,
    "value": value,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}

class FeedClass {
  int id;
  String title;
  String location;
  String photo;
  String isFeed;
  String thumbnail;
  int isPremium;
  String? description;
  AddedBy addedBy;
  DateTime createdAt;
  DateTime updatedAt;

  FeedClass({
    required this.id,
    required this.title,
    required this.location,
    required this.photo,
    required this.isFeed,
    required this.thumbnail,
    required this.isPremium,
    required this.description,
    required this.addedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FeedClass.fromJson(Map<String, dynamic> json) => FeedClass(
    id: json["id"],
    title: json["title"].toString(),
    location: json["location"].toString(),
    photo: json["photo"].toString(),
    isFeed: json["is_feed"].toString(),
    thumbnail: json["thumbnail"].toString(),
    isPremium: json["is_premium"],
    description: json["description"].toString(),
    addedBy: AddedBy.fromJson(json["added_by"]),
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "location": location,
    "photo": photo,
    "is_feed": isFeed,
    "thumbnail": thumbnail,
    "is_premium": isPremium,
    "description": description,
    "added_by": addedBy.toJson(),
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}