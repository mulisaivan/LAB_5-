import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import '../models/post.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    
    try {
      _database = await _initDatabase();
      return _database!;
    } catch (e) {
      throw Exception('Database initialization failed: $e');
    }
  }

  Future<Database> _initDatabase() async {
    try {
      Directory documentsDirectory = await getApplicationDocumentsDirectory();
      String path = join(documentsDirectory.path, 'posts.db');
      
      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
        onOpen: (db) {
          print('Database opened successfully');
        },
      );
    } catch (e) {
      throw Exception('Failed to open database: $e');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE posts(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          author TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT
        )
      ''');
      print('Database table created successfully');
    } catch (e) {
      throw Exception('Failed to create table: $e');
    }
  }

  // CREATE
  Future<int> insertPost(Post post) async {
    try {
      Database db = await database;
      
      if (post.title.isEmpty || post.content.isEmpty || post.author.isEmpty) {
        throw Exception('Post title, content, and author cannot be empty');
      }
      
      int id = await db.insert('posts', post.toMap());
      return id;
    } catch (e) {
      throw Exception('Failed to insert post: $e');
    }
  }

  // READ ALL
  Future<List<Post>> getAllPosts() async {
    try {
      Database db = await database;
      
      List<Map<String, dynamic>> maps = await db.query(
        'posts',
        orderBy: 'created_at DESC',
      );
      
      return List.generate(maps.length, (i) {
        try {
          return Post.fromMap(maps[i]);
        } catch (e) {
          throw Exception('Corrupted data at index $i: $e');
        }
      });
    } catch (e) {
      throw Exception('Failed to fetch posts: $e');
    }
  }

  // READ SINGLE
  Future<Post?> getPost(int id) async {
    try {
      Database db = await database;
      
      List<Map<String, dynamic>> maps = await db.query(
        'posts',
        where: 'id = ?',
        whereArgs: [id],
      );
      
      if (maps.isNotEmpty) {
        return Post.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch post: $e');
    }
  }

  // UPDATE
  Future<int> updatePost(Post post) async {
    try {
      Database db = await database;
      
      if (post.id == null) {
        throw Exception('Post ID cannot be null for update');
      }
      
      post.updatedAt = DateTime.now();
      
      return await db.update(
        'posts',
        post.toMap(),
        where: 'id = ?',
        whereArgs: [post.id],
      );
    } catch (e) {
      throw Exception('Failed to update post: $e');
    }
  }

  // DELETE
  Future<int> deletePost(int id) async {
    try {
      Database db = await database;
      return await db.delete(
        'posts',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete post: $e');
    }
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
    }
  }
}