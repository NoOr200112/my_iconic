import 'package:flutter/material.dart';
import 'RunwayDatabase.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<List<Brand>> _fetchBrands() async {
    return await RunwayDatabase().getBrands(); // Fetch brands from the database
  }

  void _logout(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
          (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show SnackBar upon building the widget.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Bienvenue à ton compte'),
          duration: const Duration(seconds: 3),
        ),
      );
    });

    return Scaffold(
      backgroundColor: Colors.deepPurple[200]!,
      appBar: AppBar(
        title: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: const Text(
            'Bienvenue à La Vie sur Podium',
            style: TextStyle(fontSize: 22),
          ),
        ),
        backgroundColor: Colors.deepPurple[400]!,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.deepPurple[200]!,
        child: ListView(
          padding: const EdgeInsets.all(0),
          children: [
            const DrawerHeader(child: Icon(Icons.favorite, size: 48)),
            ..._buildBrandList(), // Generate brand list from a separate method
          ],
        ),
      ),
      body: FutureBuilder<List<Brand>>(
        future: _fetchBrands(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No brands found"));
          }

          final brands = snapshot.data!;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal, // Horizontal scrolling for brands
            child: Row(
              children: brands.map((brand) {
                return Container(
                  width: 250,
                  margin: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(brand.logoPath, height: 100, fit: BoxFit.cover),
                      const SizedBox(height: 8.0),
                      Text(
                        brand.name,
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 8.0),
                      FutureBuilder<List<Video>>(
                        future: RunwayDatabase().getVideosForBrand(brand.id!), // Fetch videos for this brand
                        builder: (context, videoSnapshot) {
                          if (videoSnapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          } else if (videoSnapshot.hasError) {
                            return Center(child: Text("Error: ${videoSnapshot.error}"));
                          } else if (!videoSnapshot.hasData || videoSnapshot.data!.isEmpty) {
                            return const Text("No videos available", style: TextStyle(color: Colors.white));
                          }

                          final videos = videoSnapshot.data!;
                          print("Videos for brand ${brand.name}: ${videos.map((video) => video.videoUrl).toList()}"); // Debugging log for URLs

                          return SizedBox(
                            height: 300, // Fixed height for the video list
                            child: ListView.builder(
                              itemCount: videos.length,
                              itemBuilder: (context, index) {
                                final videoId = YoutubePlayer.convertUrlToId(videos[index].videoUrl);
                                if (videoId == null) {
                                  return Text("Invalid video URL", style: TextStyle(color: Colors.red[900]!));
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: SizedBox(
                                    height: 150,
                                    child: YoutubePlayer(
                                      controller: YoutubePlayerController(
                                        initialVideoId: videoId,
                                        flags: const YoutubePlayerFlags(
                                          autoPlay: false,
                                          loop: false,
                                        ),
                                      ),
                                      showVideoProgressIndicator: true,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildBrandList() {
    // This method builds the drawer brand list
    return [
      ListTile(title: const Text('Saint Laurent', style: TextStyle(color: Colors.black))),
      ListTile(title: const Text('Giorgio Armani', style: TextStyle(color: Colors.black))),
      ListTile(title: const Text('Balenciaga', style: TextStyle(color: Colors.black))),
      ListTile(title: const Text('Christian Dior', style: TextStyle(color: Colors.black))),
      ListTile(title: const Text('Fendi', style: TextStyle(color: Colors.black))),
      ListTile(title: const Text('Versace', style: TextStyle(color: Colors.black))),
      ListTile(title: const Text('Louis Vuitton', style: TextStyle(color: Colors.black))),
      ListTile(title: const Text('Prada', style: TextStyle(color: Colors.black))),
      ListTile(title: const Text('Chanel', style: TextStyle(color: Colors.black))),
      ListTile(title: const Text('Hermès', style: TextStyle(color: Colors.black))),
    ];
  }
}
