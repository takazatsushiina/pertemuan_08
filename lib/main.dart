import 'package:flutter/material.dart';
import 'models/post_model.dart';
import 'models/photo_model.dart';
import 'services/post_service.dart';
import 'services/photo_service.dart';

void main() {
  runApp(MaterialApp(home: MyApp(), title: "Pertemuan 8 - Post Content"));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Aditia",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: const Color.fromARGB(255, 224, 213, 213),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 119, 1, 72),
      ),
      body: PostPage(),
    );
  }
}

class PostPage extends StatefulWidget {
  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  late Future<List<PostModel>> futurePosts;
  late Future<List<PhotoModel>> futurePhotos;

  // Untuk tracking tampilan saat ini (posts atau photos)
  bool showPosts = true;

  @override
  void initState() {
    super.initState();
    futurePosts = PostService.getPosts();
    futurePhotos = PhotoService.getPhotos();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Konten Utama
        showPosts ? buildPostsView() : buildPhotosView(),

        // Floating Action Buttons - Posisi kiri untuk Home, kanan untuk Image
        // Button Home (kiri bawah)
        Positioned(
          bottom: 16.0,
          left: 16.0,
          child: FloatingActionButton(
            heroTag: "btnHome",
            onPressed: () {
              setState(() {
                showPosts = true;
              });
            },
            backgroundColor: showPosts
                ? const Color.fromARGB(255, 119, 1, 72)
                : Colors.grey,
            child: const Icon(Icons.home, color: Colors.white),
          ),
        ),

        // Button Image (kanan bawah)
        Positioned(
          bottom: 16.0,
          right: 16.0,
          child: FloatingActionButton(
            heroTag: "btnGallery",
            onPressed: () {
              setState(() {
                showPosts = false;
              });
            },
            backgroundColor: !showPosts
                ? const Color.fromARGB(255, 119, 1, 72)
                : Colors.grey,
            child: const Icon(Icons.image, color: Colors.white),
          ),
        ),
      ],
    );
  }

  // View untuk menampilkan postingan
  Widget buildPostsView() {
    return FutureBuilder<List<PostModel>>(
      future: futurePosts,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final posts = snapshot.data!;
          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(post.body, style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              );
            },
          );
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }

  // View untuk menampilkan gambar
  Widget buildPhotosView() {
    return FutureBuilder<List<PhotoModel>>(
      future: futurePhotos,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final photos = snapshot.data!;
          return ListView.builder(
            itemCount: photos.length,
            itemBuilder: (context, index) {
              final photo = photos[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                elevation: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Menampilkan gambar dari URL
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                      child: Image.network(
                        photo.downloadUrl,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 200,
                            color: Colors.grey[300],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(Icons.error, color: Colors.red),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Author: ${photo.author}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dimensions: ${photo.width} x ${photo.height}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
