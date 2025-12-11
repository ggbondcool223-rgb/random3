import 'dart:convert';

import 'package:intl/intl.dart';

class ProjectEntity {
  int id;
  DateTime createdTime;
  String name;
  List<String> list;
  Map<String, int>? weights;
  bool useWeight;
  int excludeRecentCount;
  String? category;
  List<String>? tags;

  ProjectEntity({
    required this.id,
    required this.createdTime,
    required this.name,
    required this.list,
    this.weights,
    this.useWeight = false,
    this.excludeRecentCount = 0,
    this.category,
    this.tags,
  });

  factory ProjectEntity.fromJson(Map<String, dynamic> json) {
    Map<String, int>? weightsMap;
    if (json['weights'] != null && json['weights'].toString().isNotEmpty) {
      try {
        weightsMap = Map<String, int>.from(jsonDecode(json['weights']));
      } catch (e) {
        weightsMap = null;
      }
    }
    List<String>? tagsList;
    if (json['tags'] != null && json['tags'].toString().isNotEmpty) {
      try {
        tagsList = (jsonDecode(json['tags']) as List).map((e) => e as String).toList();
      } catch (e) {
        tagsList = null;
      }
    }
    return ProjectEntity(
      id: json['id'],
      createdTime: DateTime.parse(json['createdTime']),
      name: json['name'],
      list: (jsonDecode(json['list']) as List)
          .map((e) => e as String)
          .toList(),
      weights: weightsMap,
      useWeight: (json['useWeight'] ?? 0) == 1,
      excludeRecentCount: json['excludeRecentCount'] ?? 0,
      category: json['category'],
      tags: tagsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdTime': createdTime.toIso8601String(),
      'name': name,
      'list': jsonEncode(list),
      if (weights != null) 'weights': jsonEncode(weights),
      'useWeight': useWeight ? 1 : 0,
      'excludeRecentCount': excludeRecentCount,
      if (category != null) 'category': category,
      if (tags != null && tags!.isNotEmpty) 'tags': jsonEncode(tags),
    };
  }
}

class RecordEntity {
  int id;
  DateTime createdTime;
  String name;
  String content;

  RecordEntity({required this.id, required this.createdTime, required this.name, required this.content});

  factory RecordEntity.fromJson(Map<String, dynamic> json) {
    return RecordEntity(
      id: json['id'],
      createdTime: DateTime.parse(json['createdTime']),
      name: json['name'],
      content: json['content'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdTime': createdTime.toIso8601String(),
      'name': name,
      'content': content,
    };
  }

  String get createdTimeStr => DateFormat('MM/dd/yyyy HH:mm:ss').format(createdTime);
}