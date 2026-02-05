import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
// Ensure these imports match your file names
import 'package:MOVIE_DB/view.dart'; // PremiumPlayerPage
import 'package:MOVIE_DB/list.dart'; // ListPage (Search Screen)

class CyberHomePage extends StatefulWidget {
  const CyberHomePage({super.key});

  @override
  State<CyberHomePage> createState() => _CyberHomePageState();
}

class _CyberHomePageState extends State<CyberHomePage> {

  
  final String apiKey = "f9dd9eafb83acfdeb6a661aa645b7b9e";
  List trendingList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTrending();
  }

  Future<void> fetchTrending() async {
    try {
      final response = await http.get(
        Uri.parse("https://api.themoviedb.org/3/trending/all/day?api_key=$apiKey"),
      );
      if (response.statusCode == 200) {
        setState(() {
          trendingList = json.decode(response.body)['results'];
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("System Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      body: isLoading 
          ? const Center(child: CircularProgressIndicator(color: Colors.greenAccent, strokeWidth: 1))
          : CustomScrollView(
              slivers: [
                _buildAppBar(),
                if (trendingList.isNotEmpty) SliverToBoxAdapter(child: _buildHeroStage(trendingList[0])),
                
                SliverToBoxAdapter(child: _buildSectionTitle("TRENDING_UPLINKS")),
                SliverToBoxAdapter(child: _buildHorizontalGrid(trendingList)),
                
                SliverToBoxAdapter(child: _buildSectionTitle("NEURAL_RECOMMENDATIONS")),
                SliverToBoxAdapter(child: _buildHorizontalGrid(trendingList.reversed.toList())),
                
                // DEVELOPER CREDIT FOOTER
                SliverToBoxAdapter(child: _buildCodegenFooter()),
                
                const SliverPadding(padding: EdgeInsets.only(bottom: 50)),
              ],
            ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      floating: true,
      centerTitle: true,
      title: Text("MOVIE_DB", 
        style: GoogleFonts.orbitron(
          color: Colors.white, 
          fontSize: 16, 
          letterSpacing: 8, 
          fontWeight: FontWeight.bold
        )
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.radar, color: Colors.greenAccent, size: 22),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ListPage())),
        ),
        const SizedBox(width: 15),
      ],
    );
  }

 Widget _buildHeroStage(dynamic movie) {
  final title = (movie['title'] ?? movie['name'] ?? 'UNKNOWN_ENTITY').toString().toUpperCase();
  final backdrop = movie['backdrop_path'];

  return TweenAnimationBuilder(
    duration: const Duration(milliseconds: 800),
    tween: Tween<double>(begin: 0, end: 1),
    builder: (context, double value, child) {
      return Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: child,
        ),
      );
    },
    child: Container(
      height: 520,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Stack(
          children: [
            TweenAnimationBuilder(
              duration: const Duration(seconds: 10),
              tween: Tween<double>(begin: 1.0, end: 1.1),
              builder: (context, double scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    decoration: BoxDecoration(
                      image: backdrop != null
                          ? DecorationImage(
                              image: NetworkImage("https://image.tmdb.org/t/p/w1280$backdrop"),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                  ),
                );
              },
            ),

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.95),
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                  ],
                  stops: const [0.1, 0.5, 1.0],
                ),
              ),
            ),

            _buildScanningLine(),

            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildPulseIndicator(),
                      const SizedBox(width: 8),
                      Text("LINK_STABLE // FEATURED_UPLINK",
                          style: GoogleFonts.shareTechMono(
                            color: Colors.greenAccent,
                            fontSize: 10,
                            letterSpacing: 2,
                          )),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: GoogleFonts.orbitron(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      shadows: [
                        const Shadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 4)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  // Action Buttons
                  Row(
                    children: [
                      _buildGlassButton("INITIALIZE", Icons.play_arrow, true, () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => PremiumPlayerPage(item: movie)));
                      }),
                      const SizedBox(width: 15),
                      _buildGlassButton("SEARCH", Icons.radar, false, () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const ListPage()));
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}


Widget _buildScanningLine() {
  return TweenAnimationBuilder(
    duration: const Duration(seconds: 4),
    tween: Tween<double>(begin: 0, end: 1),
    onEnd: () {}, // Handled by repeating controller in a real State
    builder: (context, double value, child) {
      return Positioned(
        top: 520 * value,
        left: 0,
        right: 0,
        child: Container(
          height: 1,
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.greenAccent.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              )
            ],
            gradient: LinearGradient(
              colors: [Colors.transparent, Colors.greenAccent.withOpacity(0.5), Colors.transparent],
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildPulseIndicator() {
  return TweenAnimationBuilder(
    duration: const Duration(milliseconds: 1000),
    tween: Tween<double>(begin: 0.3, end: 1.0),
    builder: (context, double opacity, child) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Colors.greenAccent.withOpacity(opacity),
          shape: BoxShape.circle,
        ),
      );
    },
  );
}

Widget _buildGlassButton(String label, IconData icon, bool primary, VoidCallback onTap) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: primary ? Colors.greenAccent : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: primary ? Colors.greenAccent : Colors.white24),
        boxShadow: primary ? [BoxShadow(color: Colors.greenAccent.withOpacity(0.3), blurRadius: 15)] : [],
      ),
      child: Row(
        children: [
          Icon(icon, color: primary ? Colors.black : Colors.white, size: 18),
          const SizedBox(width: 10),
          Text(label,
              style: GoogleFonts.shareTechMono(
                color: primary ? Colors.black : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              )),
        ],
      ),
    ),
  );
}

  Widget _buildHorizontalGrid(List list) {
    return SizedBox(
      height: 260,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemCount: list.length,
        itemBuilder: (context, index) {
          final item = list[index];
          final poster = item['poster_path'];
          return GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PremiumPlayerPage(item: item))),
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0D0D),
                        border: Border.all(color: Colors.white.withOpacity(0.03)),
                        image: poster != null 
                          ? DecorationImage(image: NetworkImage("https://image.tmdb.org/t/p/w500$poster"), fit: BoxFit.cover)
                          : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text((item['title'] ?? item['name'] ?? '...').toString().toUpperCase(), 
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 11, letterSpacing: 1)),
                  const SizedBox(height: 4),
                  Text("SCORE: ${item['vote_average']}", 
                    style: GoogleFonts.shareTechMono(color: Colors.greenAccent.withOpacity(0.7), fontSize: 9)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, bool isPrimary, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isPrimary ? Colors.greenAccent : Colors.transparent,
          border: Border.all(color: isPrimary ? Colors.greenAccent : Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isPrimary ? Colors.black : Colors.white, size: 16),
            const SizedBox(width: 8),
            Text(label, 
              style: GoogleFonts.shareTechMono(
                color: isPrimary ? Colors.black : Colors.white, 
                fontSize: 11, 
                fontWeight: FontWeight.bold
              )
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 15),
      child: Text("// $title", 
        style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 11, letterSpacing: 2)),
    );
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
}}