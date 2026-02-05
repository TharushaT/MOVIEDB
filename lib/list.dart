import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:MOVIE_DB/view.dart';
class ListPage extends StatefulWidget {
  const ListPage({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  String searchQuery = "the walking dead";
  late Future _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = getData();
  }

  Future getData() async {
    if (searchQuery.isEmpty) return [];

    var response = await get(
      Uri.parse(
        "https://api.themoviedb.org/3/search/multi?api_key=f9dd9eafb83acfdeb6a661aa645b7b9e&query=$searchQuery",
      ),
    );
    
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      return data["results"];
    }
    return [];
  }

  void _onSearchChanged(String value) {
    setState(() {
      searchQuery = value;
      _dataFuture = getData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020202), // Void Black
      body: Column(
        children: [
          _buildCyberHeader(),
          Expanded(
            child: FutureBuilder(
              future: _dataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildLoadingState();
                }
                if (snapshot.hasData && (snapshot.data as List).isNotEmpty) {
                  return _buildMainGrid(snapshot.data);
                }
                return _buildEmptyState();
              },
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildCyberHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("TYPE_TO_SEARCH", 
            style: GoogleFonts.orbitron(
              color: Colors.greenAccent, 
              fontSize: 10, 
              letterSpacing: 4,
              fontWeight: FontWeight.bold
            )
          ),
          const SizedBox(height: 12),
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A0A),
              border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.greenAccent.withOpacity(0.05),
                  blurRadius: 15,
                  spreadRadius: -5,
                )
              ]
            ),
            child: Row(
              children: [
                const SizedBox(width: 15),
                const Icon(Icons.search, color: Colors.greenAccent, size: 20),
                const SizedBox(width: 15),
                Expanded(
                  child: TextField(
                    onChanged: _onSearchChanged, // SEARCH ON VALUE CHANGED
                    style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 16),
                    cursorColor: Colors.greenAccent,
                    decoration: InputDecoration(
                      hintText: "ENTER_QUERY...",
                      hintStyle: GoogleFonts.shareTechMono(color: Colors.white24),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                VerticalDivider(color: Colors.white10, indent: 15, endIndent: 15),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: Icon(Icons.radar, color: Colors.white24, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainGrid(dynamic results) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Adjusts grid columns based on screen width
        int crossAxisCount = (constraints.maxWidth / 200).floor().clamp(2, 8);
        
        return GridView.builder(
          padding: const EdgeInsets.all(32),
          itemCount: results.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20,
            mainAxisSpacing: 25,
            childAspectRatio: 0.7,
          ),
          itemBuilder: (context, index) {
            final item = results[index];
            
            if (item['media_type'] == 'person') return const SizedBox.shrink();

            return _buildCyberCard(item);
          },
        );
      },
    );
  }

  Widget _buildCyberCard(dynamic item) {
    final title = (item['media_type'] == 'tv' ? item['name'] : item['title']) ?? 'UNKNOWN_ENTITY';
    final poster = item['poster_path'] ?? item['backdrop_path'];
    final rating = (item['vote_average'] ?? 0.0).toDouble();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PremiumPlayerPage(item: item),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D0D0D),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Stack(
          children: [
            // Poster
            Positioned.fill(
              child: poster != null 
                ? Image.network("https://image.tmdb.org/t/p/w500$poster", fit: BoxFit.cover)
                : const Center(child: Icon(Icons.broken_image, color: Colors.white10)),
            ),

            // Neon Overlay for Bottom Text
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black, Colors.black],
                    stops: [0.6, 0.9, 1.0],
                  ),
                ),
              ),
            ),

            // Rating Top Right
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                color: Colors.black.withOpacity(0.8),
                child: Text(rating.toStringAsFixed(1), 
                  style: GoogleFonts.shareTechMono(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ),

            // Title bottom
            Positioned(
              bottom: 10,
              left: 10,
              right: 10,
              child: Text(
                title.toUpperCase(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.orbitron(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(color: Colors.greenAccent, strokeWidth: 1)),
          const SizedBox(height: 15),
          Text("SYNCING...", style: GoogleFonts.shareTechMono(color: Colors.greenAccent, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text("NO_RESULTS_FOUND", 
        style: GoogleFonts.shareTechMono(color: Colors.white10, fontSize: 14, letterSpacing: 2)),
    );
  }
}



Widget _buildCodegenFooter() {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
    decoration: BoxDecoration(
      color: Colors.black,
      border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
    ),
    child: Column(
      children: [
        // The Branding
        Text("DEVELOPED_BY", 
          style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 9, letterSpacing: 4)),
        const SizedBox(height: 8),
        Text("CODEGENLK", 
          style: GoogleFonts.orbitron(
            color: Colors.greenAccent, 
            fontSize: 16, 
            fontWeight: FontWeight.bold,
            letterSpacing: 8
          )
        ),
        
        const SizedBox(height: 25),
        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.greenAccent.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Text("// SYSTEM_INTEGRITY_LOG", 
                style: GoogleFonts.shareTechMono(color: Colors.greenAccent, fontSize: 10)),
              const SizedBox(height: 8),
              Text(
                "THIS IS A NON-PROFIT OPEN-SOURCE TECH DEMONSTRATION. "
                "WE DO NOT HOST FILES OR RUN ADS. IF YOU ENJOY THE ART, "
                "PLEASE SUPPORT THE ORIGINAL CREATORS THROUGH OFFICIAL CHANNELS.",
                textAlign: TextAlign.center,
                style: GoogleFonts.shareTechMono(
                  color: Colors.white38, 
                  fontSize: 9, 
                  height: 1.5
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        InkWell(
          onTap: () {
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.code, color: Colors.white24, size: 14),
              const SizedBox(width: 8),
              Text("ACCESS_SOURCE_ON_GITHUB", 
                style: GoogleFonts.shareTechMono(
                  color: Colors.white24, 
                  fontSize: 10, 
                  decoration: TextDecoration.underline
                )
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 15),
        Text("V3.0.1", 
          style: GoogleFonts.shareTechMono(color: Colors.white10, fontSize: 8)),
      ],
    ),
  );
}