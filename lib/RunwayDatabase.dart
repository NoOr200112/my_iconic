import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Brand {
  final int? id;
  final String name;
  final String logoPath;

  Brand({
    this.id,
    required this.name,
    required this.logoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'logoPath': logoPath,
    };
  }

  static Brand fromMap(Map<String, dynamic> map) {
    return Brand(
      id: map['id'],
      name: map['name'],
      logoPath: map['logoPath'],
    );
  }
}

class Video {
  final int? id;
  final int brandId;
  final String videoUrl;

  Video({
    this.id,
    required this.brandId,
    required this.videoUrl,
    });
  Map<String, dynamic> toMap(){
    return{
      'id': id,
      'brandId': brandId,
      'videoUrl' : videoUrl,
    };
  }
  static Video fromMap(Map<String, dynamic> map){
    return Video(
      id: map['id'],
    brandId: map['brandId'],
    videoUrl: map['videoUrl'],
    );
  }
}

class RunwayDatabase {
  static final RunwayDatabase _instance = RunwayDatabase._internal();
  factory RunwayDatabase() => _instance;
  static Database? _database;

  RunwayDatabase._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'runwayDatabase.db');
    return await openDatabase(path, version: 1, onCreate: (db, version) async {
        // Create brands table
        await db.execute('''
          CREATE TABLE brands(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            logoPath TEXT NOT NULL
          )
        ''');

        // Create videos table
        await db.execute('''
          CREATE TABLE videos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            brandId INTEGER NOT NULL,
            videoUrl TEXT NOT NULL,
            FOREIGN KEY (brandId) REFERENCES brands (id) ON DELETE CASCADE
          )
        ''');


        // Insert example brands
        await _insertSampleBrands(db);
        await _insertSampleVideos(db);

      },
    );
  }

  Future<void> _insertSampleBrands(Database db) async {
    final brands = [
      Brand(
        name: 'Fendi',
        logoPath: 'assets/brands/fendi.png',
      ),
      Brand(
        name: 'Balenciaga',
        logoPath: 'assets/brands/Balenciaga.jpg', // Path for the logo image
      ),
      Brand(
        name: 'Saint Laurent',
        logoPath: 'assets/brands/SaintLaurent.jpeg', // Path for the logo image
      ),
    ];

    for (var brand in brands) {
      await db.insert(
        'brands',
        brand.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }


  Future<void> _insertSampleVideos(Database db) async {
    final videos = [
      Video(brandId: 1, videoUrl: 'https://youtu.be/2-_YRqv1krA?si=FwTAf_aE1v-ayYvf'),
      Video(brandId: 1, videoUrl: 'https://youtu.be/j4w6KzeHy0I?si=DtyomM_xJU6PDudj'),
      Video(brandId: 1, videoUrl: 'https://youtu.be/vWHhRAzUqfg?si=izcSyfNLCrV-qLrj'),
      Video(brandId: 1, videoUrl: 'https://youtu.be/TgRCPfauDsw?si=VAB1vLOMKWTP-F2j'),
      Video(brandId: 1, videoUrl: 'https://youtu.be/Hbo2ZXIVh3c?si=PY8ziOwCXB0Vtw_O'),
      Video(brandId: 2, videoUrl: 'https://youtu.be/OCPCeQL0xJQ?si=sh4MvMr9x5g0HNKu'),
      Video(brandId: 2, videoUrl: 'https://youtu.be/FzURYHe5bEA?si=6Dy7C0oQNLMAkDSQ'),
      Video(brandId: 3, videoUrl: 'https://youtu.be/SVSKlT8V-lI?si=jSjCYxTBLWFP5Z3T'),
      Video(brandId: 3, videoUrl: 'https://youtu.be/8qX8C8kl7j0?si=EXCf_5tjfzH7mGYM'),
      Video(brandId: 3, videoUrl: 'https://youtu.be/0Q_Z1sC5N0o?si=TLwAGr4rFDIqj4PG'),
    ];

    for (var video in videos) {
      await db.insert(
        'videos',
        video.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }


  Future<List<Brand>> getBrands() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('brands');

    return List.generate(maps.length, (i) {
      return Brand.fromMap(maps[i]);
    });
  }

  Future<List<Video>> getVideosForBrand(int brandId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'videos',
      where: 'brandId = ?',
      whereArgs: [brandId],
    );

    return List.generate(maps.length, (i) {
      return Video.fromMap(maps[i]);
    });
  }
}
